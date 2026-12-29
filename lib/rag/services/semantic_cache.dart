import 'dart:typed_data';

import 'package:gita/rag/bloc/rag_bloc.dart';
import 'package:gita/rag/services/bm25_retriever.dart';

/// Matches new questions against cached RAG answers using:
/// 1. Exact cache key match (O(1))
/// 2. Cosine similarity on query embeddings (when an embedding engine is active)
/// 3. Normalized token Jaccard overlap (pure-Dart fallback, works everywhere)
class SemanticCache {
  const SemanticCache._();

  /// Bump when retrieval, stopwords, guardrails, or prompts change so stale
  /// persisted answers are automatically bypassed.
  static const String cacheVersion = 'v10';

  /// Minimum cosine similarity for a vector semantic cache hit.
  static const double vectorThreshold = 0.92;

  /// Minimum token-set Jaccard overlap for a lexical paraphrase cache hit.
  static const double tokenThreshold = 0.78;

  /// Builds the scope prefix so answers never bleed across engines, languages,
  /// styles, or different follow-up contexts.
  static String scopePrefix({
    required String engineName,
    required String languageCode,
    required String styleName,
    required String previousQuestion,
  }) =>
      '$cacheVersion|$engineName|$languageCode|$styleName|${previousQuestion.toLowerCase()}|';

  /// Looks up the best matching [CachedRagEntry] inside [cache] for [question]
  /// within the same [scopePrefix]. Returns `null` on a miss.
  static SemanticCacheHit? lookup({
    required Map<String, CachedRagEntry> cache,
    required String scopePrefix,
    required String question,
    Float32List? queryEmbedding,
    double minVectorSimilarity = vectorThreshold,
    double minTokenOverlap = tokenThreshold,
  }) {
    final exactKey = '$scopePrefix${question.toLowerCase()}';
    final exact = cache[exactKey];
    if (exact != null) {
      return SemanticCacheHit(
        key: exactKey,
        entry: exact,
        matchType: SemanticMatchType.exact,
        score: 1.0,
      );
    }

    final queryTokens = Bm25Retriever.tokenize(question).toSet();
    SemanticCacheHit? bestVectorHit;
    SemanticCacheHit? bestTokenHit;

    for (final mapEntry in cache.entries) {
      if (!mapEntry.key.startsWith(scopePrefix)) continue;
      final cached = mapEntry.value;

      // 1. Vector cosine similarity (when both embeddings exist & match dims).
      final cachedVec = cached.embedding;
      if (queryEmbedding != null &&
          cachedVec != null &&
          cachedVec.length == queryEmbedding.length) {
        final sim = _dotProduct(queryEmbedding, cachedVec);
        if (sim >= minVectorSimilarity &&
            (bestVectorHit == null || sim > bestVectorHit.score)) {
          bestVectorHit = SemanticCacheHit(
            key: mapEntry.key,
            entry: cached,
            matchType: SemanticMatchType.vector,
            score: sim,
          );
        }
      }

      // 2. Lexical Jaccard overlap fallback (works without an embedding model).
      if (queryTokens.isNotEmpty) {
        final cachedQ =
            cached.question ?? mapEntry.key.substring(scopePrefix.length);
        final cachedTokens = Bm25Retriever.tokenize(cachedQ).toSet();
        if (cachedTokens.isEmpty) continue;
        final overlap = _jaccard(queryTokens, cachedTokens);
        if (overlap >= minTokenOverlap &&
            (bestTokenHit == null || overlap > bestTokenHit.score)) {
          bestTokenHit = SemanticCacheHit(
            key: mapEntry.key,
            entry: cached,
            matchType: SemanticMatchType.token,
            score: overlap,
          );
        }
      }
    }

    return bestVectorHit ?? bestTokenHit;
  }

  static double _dotProduct(Float32List a, List<double> b) {
    var sum = 0.0;
    for (var i = 0; i < a.length; i++) {
      sum += a[i] * b[i];
    }
    return sum;
  }

  static double _jaccard(Set<String> a, Set<String> b) {
    final intersection = a.intersection(b).length;
    if (intersection == 0) return 0.0;
    final union = a.length + b.length - intersection;
    return union == 0 ? 0.0 : intersection / union;
  }
}

enum SemanticMatchType { exact, vector, token }

class SemanticCacheHit {
  const SemanticCacheHit({
    required this.key,
    required this.entry,
    required this.matchType,
    required this.score,
  });

  final String key;
  final CachedRagEntry entry;
  final SemanticMatchType matchType;
  final double score;
}
