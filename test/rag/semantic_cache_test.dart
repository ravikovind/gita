import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gita/rag/bloc/rag_bloc.dart';
import 'package:gita/rag/services/semantic_cache.dart';

void main() {
  final scope = SemanticCache.scopePrefix(
    engineName: 'Retrieval Mode',
    languageCode: 'en',
    styleName: 'concise',
    previousQuestion: '',
  );

  final cache = <String, CachedRagEntry>{
    '${scope}how to control anger': const CachedRagEntry(
      answer: 'Anger arises from unfulfilled desire (BG 2.62-63).',
      refs: ['2.62', '2.63'],
      question: 'how to control anger',
      embedding: [1.0, 0.0, 0.0, 0.0],
    ),
  };

  test('exact cache match hits with score 1.0', () {
    final hit = SemanticCache.lookup(
      cache: cache,
      scopePrefix: scope,
      question: 'How to control anger',
    );
    expect(hit, isNotNull);
    expect(hit!.matchType, SemanticMatchType.exact);
    expect(hit.score, 1.0);
  });

  test('token Jaccard catches rephrased questions without embeddings', () {
    final hit = SemanticCache.lookup(
      cache: cache,
      scopePrefix: scope,
      question: 'how can I control my anger?',
    );
    expect(hit, isNotNull);
    expect(hit!.matchType, SemanticMatchType.token);
    expect(hit.entry.refs, ['2.62', '2.63']);
  });

  test('vector cosine hits when similarity >= threshold', () {
    final hit = SemanticCache.lookup(
      cache: cache,
      scopePrefix: scope,
      question: 'ways to manage wrath',
      queryEmbedding: Float32List.fromList([0.96, 0.28, 0.0, 0.0]),
    );
    expect(hit, isNotNull);
    expect(hit!.matchType, SemanticMatchType.vector);
    expect(hit.score, greaterThanOrEqualTo(SemanticCache.vectorThreshold));
  });

  test('unrelated query or different scope misses', () {
    final unrelated = SemanticCache.lookup(
      cache: cache,
      scopePrefix: scope,
      question: 'what is cosmic universal form?',
      queryEmbedding: Float32List.fromList([0.0, 1.0, 0.0, 0.0]),
    );
    expect(unrelated, isNull);

    final wrongScope = SemanticCache.lookup(
      cache: cache,
      scopePrefix: SemanticCache.scopePrefix(
        engineName: 'Retrieval Mode',
        languageCode: 'hi',
        styleName: 'concise',
        previousQuestion: '',
      ),
      question: 'how to control anger',
    );
    expect(wrongScope, isNull);
  });
}
