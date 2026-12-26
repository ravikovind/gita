import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gita/data/models/chapter.dart';
import 'package:gita/data/models/shloka.dart';
import 'package:gita/rag/services/bm25_retriever.dart';

/// Real-world retrieval benchmark across all 18 chapters / 701 verses.
void main() {
  late Bm25Retriever retriever;

  setUpAll(() {
    final chaptersJson = jsonDecode(
      File('gita/chapters.json').readAsStringSync(),
    ) as List<dynamic>;
    final shlokasJson = jsonDecode(
      File('gita/shlokas.json').readAsStringSync(),
    ) as List<dynamic>;
    final commentaryJson = jsonDecode(
      File('gita/commentary.json').readAsStringSync(),
    ) as List<dynamic>;

    final commByRef = <String, Map<String, dynamic>>{};
    for (final ch in commentaryJson) {
      final cn = ch['chapter_number'];
      for (final v in (ch['shlokas'] as List<dynamic>)) {
        commByRef['$cn.${v['verse_number']}'] = v as Map<String, dynamic>;
      }
    }

    final shlokasByCh = <int, List<dynamic>>{};
    for (final ch in shlokasJson) {
      final cn = int.parse('${ch['chapter_number']}');
      shlokasByCh[cn] = ch['shlokas'] as List<dynamic>;
    }

    final chapters = <Chapter>[];
    for (final c in chaptersJson) {
      final cn = int.parse('${c['chapter_number']}');
      final rawShlokas = shlokasByCh[cn] ?? const <dynamic>[];
      final merged = rawShlokas.map((raw) {
        final v = raw as Map<String, dynamic>;
        final vn = v['verse_number'];
        final comm = commByRef['$cn.$vn'] ?? const <String, dynamic>{};
        return Shloka.fromJson({...v, ...comm});
      }).toList(growable: false);
      chapters.add(
        Chapter.fromJson(c as Map<String, dynamic>).copyWith(shlokas: merged),
      );
    }

    retriever = Bm25Retriever()..indexChapters(chapters);
  });

  test('indexes all 701 Bhagavad Gita shlokas', () {
    expect(retriever.documentCount, 701);
  });

  test('supports exact references including Devanagari digits and adhyay', () {
    expect(retriever.search('2.47').first.citation, 'BG 2.47');
    expect(retriever.search('२.४७').first.citation, 'BG 2.47');
    expect(retriever.search('adhyay 18 shlok 66').first.citation, 'BG 18.66');
    expect(retriever.search('अध्याय 2 श्लोक 47').first.citation, 'BG 2.47');
    expect(Bm25Retriever.extractChapterReference('chapter 11 summary'), 11);
    expect(Bm25Retriever.extractChapterReference('अध्याय 2'), 2);
  });

  test('achieves strong Hit@5 across curated EN, HI & Hinglish queries', () {
    const evalCases = <(String, Set<String>)>[
      ('right to work never to fruits', {'BG 2.47'}),
      ('abandon all dharmas surrender to me alone', {'BG 18.66'}),
      ('soul cannot be cut by weapons or burned by fire', {'BG 2.23'}),
      ('I feel angry and lose control of mind', {'BG 2.62', 'BG 2.63', 'BG 16.21', 'BG 3.37'}),
      ('how to control restless mind with practice and detachment', {'BG 6.34', 'BG 6.35', 'BG 6.26'}),
      ('whenever dharma declines I manifest', {'BG 4.7', 'BG 4.8'}),
      ('offer me a leaf flower fruit or water with devotion', {'BG 9.26'}),
      ('krodh kaise control kare', {'BG 2.62', 'BG 2.63', 'BG 16.21', 'BG 3.37'}),
      ('कर्म करने में ही तेरा अधिकार है', {'BG 2.47'}),
      ('मन को वश में कैसे करें अभ्यास वैराग्य', {'BG 6.35', 'BG 6.34', 'BG 6.26'}),
      ('dhritarashtra asked sanjaya battlefield kurukshetra', {'BG 1.1'}),
      ('equanimity in success and failure', {'BG 2.48', 'BG 2.38'}),
      ('steadfast wisdom sthitaprajna', {'BG 2.54', 'BG 2.55', 'BG 2.56'}),
      ('three gunas sattva rajas tamas', {'BG 14.5', 'BG 14.6', 'BG 14.7', 'BG 14.8', 'BG 14.9', 'BG 14.10'}),
    ];

    var hit1 = 0;
    var hit5 = 0;
    var mrr = 0.0;

    for (final (query, expected) in evalCases) {
      final results = retriever.search(query, topK: 5);
      final rankIdx = results.indexWhere((r) => expected.contains(r.citation));
      if (rankIdx == 0) hit1++;
      if (rankIdx != -1) {
        hit5++;
        mrr += 1.0 / (rankIdx + 1);
      }
      // ignore: avoid_print
      print(
        '${rankIdx != -1 ? "HIT@${rankIdx + 1}" : "MISS  "} | $query -> '
        '${results.take(3).map((r) => r.citation).join(", ")}',
      );
    }

    final n = evalCases.length;
    // ignore: avoid_print
    print(
      'BM25 Eval: Hit@1=$hit1/$n (${(100 * hit1 / n).toStringAsFixed(0)}%), '
      'Hit@5=$hit5/$n (${(100 * hit5 / n).toStringAsFixed(0)}%), '
      'MRR=${(mrr / n).toStringAsFixed(3)}',
    );
    expect(hit5 / n, greaterThanOrEqualTo(0.8));
  });
}
