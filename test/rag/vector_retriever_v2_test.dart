import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gita/rag/services/vector_retriever.dart';

void main() {
  Uint8List buildV2Bytes() {
    final meta = {
      'model': 'test-model',
      'dims': 4,
      'types': ['verse_en', 'commentary'],
      'sources': ['etssa+etsga', 'scetssa'],
      'authors': ['Swami Sivananda Ji', 'Sri Ramanujacharya'],
      'translators': [''],
      'traditions': ['Core Translation', 'Vishishtadvaita'],
      'langs': ['en'],
      'items': [
        ['BG-1.1:verse:en', 0, 1, [1], 0, 0, 0, 0, 0],
        ['BG_1.1-19:scetssa:0', 1, 1, [1, 2, 3], 1, 1, 0, 1, 0],
      ],
    };
    final metaBytes = utf8.encode(jsonEncode(meta));
    const count = 2;
    const dims = 4;
    final total = 16 + metaBytes.length + count * (4 + dims);
    final buf = ByteData(total);
    final out = Uint8List.view(buf.buffer);

    out.setRange(0, 4, utf8.encode('GITA'));
    buf.setUint16(4, 2, Endian.little);
    buf.setUint32(6, count, Endian.little);
    buf.setUint16(10, dims, Endian.little);
    buf.setUint32(12, metaBytes.length, Endian.little);
    out.setRange(16, 16 + metaBytes.length, metaBytes);

    var offset = 16 + metaBytes.length;
    // Entry 0: [1, 0, 0, 0]
    buf.setFloat32(offset, 1.0 / 127.0, Endian.little);
    out[offset + 4] = 127;
    offset += 4 + dims;
    // Entry 1: [0, 1, 0, 0]
    buf.setFloat32(offset, 1.0 / 127.0, Endian.little);
    out[offset + 5] = 127;
    return out;
  }

  test('loads GITA v2 metadata and supports author filtering', () {
    final retriever = VectorRetriever()..loadFromBytes(buildV2Bytes());
    expect(retriever.isLoaded, isTrue);
    expect(retriever.version, 2);
    expect(retriever.count, 2);
    expect(retriever.dimensions, 4);

    final query = Float32List.fromList([1.0, 0.0, 0.0, 0.0]);
    final unfiltered = retriever.search(query, topK: 2);
    expect(unfiltered.first.chunkId, 'BG-1.1:verse:en');

    final filtered = retriever.search(
      query,
      topK: 2,
      authorFilter: VectorRetriever.detectAuthorFilter(
        'What does Ramanujacharya say?',
      ),
    );
    expect(filtered, hasLength(1));
    expect(filtered.first.chunkId, 'BG_1.1-19:scetssa:0');
    expect(filtered.first.author, 'Sri Ramanujacharya');
    expect(filtered.first.verses, [1, 2, 3]);
  });

  test('parses real scaling/embeddings_v2.bin when present', () {
    final file = File('scaling/embeddings_v2.bin');
    if (!file.existsSync()) return;
    final retriever = VectorRetriever()..loadFromBytes(file.readAsBytesSync());
    expect(retriever.version, 2);
    expect(retriever.count, 456);
    expect(retriever.dimensions, 384);
  });
}
