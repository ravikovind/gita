import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_edge_ai/flutter_edge_ai.dart';

/// Abstraction for generating L2-normalized query embedding vectors on-device.
abstract class EmbeddingEngine {
  bool get isReady;

  Future<Float32List?> embedQuery(String query);
}

/// Fallback engine when no embedding model is installed.
class NoOpEmbeddingEngine implements EmbeddingEngine {
  const NoOpEmbeddingEngine();

  @override
  bool get isReady => false;

  @override
  Future<Float32List?> embedQuery(String query) async => null;
}

/// On-device embedding engine backed by `flutter_edge_ai`.
class EdgeAiEmbeddingEngine implements EmbeddingEngine {
  const EdgeAiEmbeddingEngine();

  @override
  bool get isReady => FlutterEdgeAi.hasActiveEmbedder();

  @override
  Future<Float32List?> embedQuery(String query) async {
    if (!isReady) return null;
    final embedder = await FlutterEdgeAi.getActiveEmbedder();
    try {
      final raw = await embedder.embed(
        EmbeddingInput.text(query),
        taskType: TaskType.retrievalQuery,
      );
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
