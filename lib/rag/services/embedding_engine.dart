import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_edge_ai/flutter_edge_ai.dart';

/// Abstraction for generating L2-normalized query embedding vectors on-device.
abstract class EmbeddingEngine {
  bool get isReady;

  Future<Float32List?> embedQuery(String query, {int? targetDimensions});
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
}

/// On-device embedding engine backed by `flutter_edge_ai` (`LlamaEmbeddingBackend`).
///
/// Supports Matryoshka (MRL) truncation via [targetDimensions] so a 768d
/// EmbeddingGemma query vector can seamlessly match a 512d or 256d index.
class EdgeAiEmbeddingEngine implements EmbeddingEngine {
  const EdgeAiEmbeddingEngine();

  @override
  bool get isReady => FlutterEdgeAi.hasActiveEmbedder();

  @override
  Future<Float32List?> embedQuery(
    String query, {
    int? targetDimensions,
  }) async {
    if (!isReady) return null;
    final embedder = await FlutterEdgeAi.getActiveEmbedder();
    try {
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
    } finally {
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
