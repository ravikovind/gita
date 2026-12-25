import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gita/data/models/chapter.dart';
import 'package:gita/data/models/shloka.dart';
import 'package:gita/rag/services/bm25_retriever.dart';
import 'package:gita/rag/services/hybrid_retriever.dart';
import 'package:gita/rag/services/vector_retriever.dart';

Uint8List _buildMockEmbeddings({
  required List<(int chapter, int verse, List<double> vec)> entries,
}) {
  final dims = entries.first.$3.length;
  final bytes = BytesBuilder();
  final header = ByteData(10)
    ..setUint8(0, 0x47) // G
    ..setUint8(1, 0x49) // I
    ..setUint8(2, 0x54) // T
    ..setUint8(3, 0x41) // A
    ..setUint16(4, 1, Endian.little)
    ..setUint16(6, entries.length, Endian.little)
    ..setUint16(8, dims, Endian.little);
  bytes.add(header.buffer.asUint8List());

  for (final (ch, v, vec) in entries) {
    final meta = ByteData(6)
      ..setUint8(0, ch)
      ..setUint8(1, v)
      ..setFloat32(2, 1.0 / 127.0, Endian.little);
    bytes.add(meta.buffer.asUint8List());
    final q = Int8List(dims);
    for (var i = 0; i < dims; i++) {
      q[i] = (vec[i] * 127).round().clamp(-127, 127);
    }
    bytes.add(Uint8List.sublistView(q));
  }
  return bytes.toBytes();
}

void main() {
  final chapters = <Chapter>[
    const Chapter(
      chapterNumber: 2,
      versesCount: 2,
      translation: 'Sankhya Yoga',
      shlokas: <Shloka>[
        Shloka(
          verseNumber: 47,
          etsga: 'Your right is to work only, never to its fruits.',
        ),
        Shloka(
          verseNumber: 48,
          etsga: 'Steadfast in Yoga, remain balanced in success and failure.',
        ),
      ],
    ),
  ];

  test('VectorRetriever parses binary index and ranks cosine similarity', () {
    final binary = _buildMockEmbeddings(
      entries: [
        (2, 47, [1.0, 0.0, 0.0]),
        (2, 48, [0.0, 1.0, 0.0]),
      ],
    );
    final vector = VectorRetriever()..loadFromBytes(binary);
    expect(vector.isLoaded, isTrue);
    expect(vector.count, 2);
    expect(vector.dimensions, 3);

    final matches = vector.search(Float32List.fromList([0.1, 0.99, 0.0]));
    expect(matches.first.chapterNumber, 2);
    expect(matches.first.verseNumber, 48);
  });

  test('HybridRetriever fuses BM25 and vector scores via RRF', () {
    final bm25 = Bm25Retriever()..indexChapters(chapters);
    final binary = _buildMockEmbeddings(
      entries: [
        (2, 47, [1.0, 0.0, 0.0]),
        (2, 48, [0.0, 1.0, 0.0]),
      ],
    );
    final vector = VectorRetriever()..loadFromBytes(binary);
    final hybrid = HybridRetriever(bm25: bm25, vector: vector);

    // Query matches 2.48 semantically even with minimal keyword overlap.
    final results = hybrid.search(
      'yoga',
      queryEmbedding: Float32List.fromList([0.0, 1.0, 0.0]),
      topK: 2,
    );
    expect(results.first.citation, 'BG 2.48');
  });
}
