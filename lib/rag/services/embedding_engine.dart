import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_edge_ai/flutter_edge_ai.dart';

/// Abstraction for generating L2-normalized query embedding vectors on-device.
abstract class EmbeddingEngine {
  bool get isReady;

  Future<Float32List?> embedQuery(String query, {int? targetDimensions});

  Future<void> dispose() async {}
}

/// Fallback engine when no embedding model is installed.
class NoOpEmbeddingEngine implements EmbeddingEngine {
  const NoOpEmbeddingEngine();

  @override
  bool get isReady => false;

  @override
  Future<Float32List?> embedQuery(
    String query, {
    int? targetDimensions,
  }) async =>
      null;

  @override
  Future<void> dispose() async {}
}

/// On-device embedding engine backed by `flutter_edge_ai` (`LlamaEmbeddingBackend`).
///
/// Reuses the loaded embedder instance across queries so subsequent searches
/// avoid cold-loading the 310 MB GGUF model from disk.
/// Supports Matryoshka (MRL) truncation via [targetDimensions] so a 768d
/// EmbeddingGemma 2 query vector seamlessly matches a 512d or 256d index.
class EdgeAiEmbeddingEngine implements EmbeddingEngine {
  EdgeAiEmbeddingEngine();

  dynamic _cachedEmbedder;

  @override
  bool get isReady => FlutterEdgeAi.hasActiveEmbedder();

  Future<dynamic> _getOrOpenEmbedder() async =>
      _cachedEmbedder ??= await FlutterEdgeAi.getActiveEmbedder();

  @override
  Future<Float32List?> embedQuery(
    String query, {
    int? targetDimensions,
  }) async {
    if (!isReady) return null;
    final embedder = await _getOrOpenEmbedder();
    final raw = await embedder.embed(
      EmbeddingInput.text(query),
      taskType: TaskType.retrievalQuery,
    );
    if (targetDimensions != null &&
        targetDimensions > 0 &&
        targetDimensions < raw.length) {
      return _l2Normalize(raw.sublist(0, targetDimensions));
    }
    return _l2Normalize(raw);
  }

  @override
  Future<void> dispose() async {
    final embedder = _cachedEmbedder;
    _cachedEmbedder = null;
    if (embedder != null) {
      await embedder.close();
    }
  }

  static Float32List _l2Normalize(List<double> values) {
    var sumSq = 0.0;
    for (final v in values) {
      sumSq += v * v;
    }
    final norm = sumSq > 0 ? math.sqrt(sumSq) : 1.0;
    final out = Float32List(values.length);
    for (var i = 0; i < values.length; i++) {
      out[i] = values[i] / norm;
    }
    return out;
  }
}
