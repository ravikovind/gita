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
  }) : vector = vector ?? VectorRetriever();

  final Bm25Retriever bm25;
  final VectorRetriever vector;

  /// Standard RRF smoothing constant.
  final int rrfK;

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

    final vectorMatches = vector.search(queryEmbedding, topK: candidatePool);
    final rrfScores = <String, double>{};
    final shlokaByKey = <String, RetrievedShloka>{};

    for (var i = 0; i < bm25Results.length; i++) {
      final item = bm25Results[i];
      final key = '${item.chapterNumber}.${item.shloka.verseNumber ?? 0}';
      shlokaByKey[key] = item;
      rrfScores[key] = (rrfScores[key] ?? 0.0) + (1.0 / (rrfK + i + 1));
    }

    for (var i = 0; i < vectorMatches.length; i++) {
      final match = vectorMatches[i];
      final key = '${match.chapterNumber}.${match.verseNumber}';
      final existing =
          shlokaByKey[key] ??
          bm25.getByReference(match.chapterNumber, match.verseNumber);
      if (existing != null) {
        shlokaByKey[key] = existing;
        rrfScores[key] = (rrfScores[key] ?? 0.0) + (1.0 / (rrfK + i + 1));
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
