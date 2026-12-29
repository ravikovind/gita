import 'dart:typed_data';

import 'package:gita/rag/models/retrieved_shloka.dart';
import 'package:gita/rag/services/bm25_retriever.dart';
import 'package:gita/rag/services/vector_retriever.dart';

/// Combines lexical [Bm25Retriever] and semantic [VectorRetriever] results
/// using Reciprocal Rank Fusion (RRF).
///
/// Falls back cleanly to BM25-only when [queryEmbedding] is omitted or when
/// [VectorRetriever] is not loaded.
class HybridRetriever {
  HybridRetriever({
    required this.bm25,
    VectorRetriever? vector,
    this.rrfK = 60,
    this.minVectorScore = 0.62,
  }) : vector = vector ?? VectorRetriever();

  final Bm25Retriever bm25;
  final VectorRetriever vector;

  /// Standard RRF smoothing constant.
  final int rrfK;

  /// Minimum raw cosine similarity required before a vector match can enter
  /// RRF fusion (prevents unrelated out-of-scope queries from bypassing
  /// abstention just because rank #1 always gets `1 / (rrfK + 1)`).
  final double minVectorScore;

  List<RetrievedShloka> search(
    String query, {
    Float32List? queryEmbedding,
    int topK = 5,
    int candidatePool = 15,
  }) {
    final bm25Results = bm25.search(query, topK: candidatePool);
    if (queryEmbedding == null || !vector.isLoaded) {
      return bm25Results.take(topK).toList(growable: false);
    }

    final authorFilter = VectorRetriever.detectAuthorFilter(query);
    final chapterFilter = Bm25Retriever.extractChapterReference(query);
    final vectorMatches = vector.search(
      queryEmbedding,
      topK: candidatePool,
      authorFilter: authorFilter,
      chapterFilter: chapterFilter,
    );
    final hasStrongVector =
        vectorMatches.isNotEmpty && vectorMatches.first.score >= minVectorScore;

    final queryTokenCount = Bm25Retriever.tokenize(query).toSet().length;
    final filteredBm25 = queryTokenCount < 3
        ? bm25Results
        : bm25Results.where((item) {
            // Drop single-word stray BM25 hits (e.g. "home" in "how to make
            // masala dosa at home") when semantic search also disagrees.
            if (item.matchedTerms.length >= 2 ||
                (item.matchedTerms.length / queryTokenCount) >= 0.34) {
              return true;
            }
            return item.score >= 45.0 || (item.score >= 9.0 && hasStrongVector);
          }).toList(growable: false);
    final rrfScores = <String, double>{};
    final shlokaByKey = <String, RetrievedShloka>{};

    for (var i = 0; i < filteredBm25.length; i++) {
      final item = filteredBm25[i];
      final key = '${item.chapterNumber}.${item.shloka.verseNumber ?? 0}';
      shlokaByKey[key] = item;
      rrfScores[key] = (rrfScores[key] ?? 0.0) + (1.0 / (rrfK + i + 1));
    }

    // Track per-verse vector rank so multiple commentary chunks for one verse
    // don't drown out other relevant verses.
    final seenVectorVerses = <String>{};
    var vectorRank = 0;
    for (final match in vectorMatches) {
      if (match.score < minVectorScore) continue;
      final key = '${match.chapterNumber}.${match.verseNumber}';
      if (match.verseNumber == 0 || !seenVectorVerses.add(key)) continue;
      vectorRank++;
      final existing =
          shlokaByKey[key] ??
          bm25.getByReference(match.chapterNumber, match.verseNumber);
      if (existing != null) {
        shlokaByKey[key] = existing;
        final boost = authorFilter != null ? 1.5 : 1.0;
        rrfScores[key] =
            (rrfScores[key] ?? 0.0) + (boost / (rrfK + vectorRank));
      }
    }

    final fused = rrfScores.entries
        .map((entry) {
          final base = shlokaByKey[entry.key]!;
          return RetrievedShloka(
            chapterNumber: base.chapterNumber,
            chapterName: base.chapterName,
            shloka: base.shloka,
            score: entry.value,
            matchedTerms: base.matchedTerms,
          );
        })
        .toList(growable: false)
      ..sort((a, b) => b.score.compareTo(a.score));

    return fused.take(topK).toList(growable: false);
  }
}
