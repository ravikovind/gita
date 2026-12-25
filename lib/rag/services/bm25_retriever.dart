import 'dart:math' as math;

import 'package:gita/data/models/chapter.dart';
import 'package:gita/data/models/shloka.dart';
import 'package:gita/rag/models/retrieved_shloka.dart';

/// Pure-Dart BM25 + exact verse-reference retriever over Bhagavad Gita chapters.
///
/// Works offline across all platforms (Android, iOS, Desktop, and Web) without
/// any native dependencies.
class Bm25Retriever {
  Bm25Retriever({
    this.k1 = 1.5,
    this.b = 0.75,
  });

  /// BM25 term-frequency saturation parameter.
  final double k1;

  /// BM25 document-length normalization parameter.
  final double b;

  final List<_IndexedDoc> _docs = <_IndexedDoc>[];
  final Map<String, int> _docFreq = <String, int>{};
  final Map<String, _IndexedDoc> _byRef = <String, _IndexedDoc>{};
  double _avgDocLength = 0;

  bool get isIndexed => _docs.isNotEmpty;
  int get documentCount => _docs.length;

  /// Builds the in-memory BM25 inverted index from loaded [chapters].
  void indexChapters(List<Chapter> chapters) {
    _docs.clear();
    _docFreq.clear();
    _byRef.clear();

    var totalLength = 0;

    for (final chapter in chapters) {
      final chNum = chapter.chapterNumber ?? 0;
      if (chNum == 0) continue;
      final chName = chapter.translation ?? chapter.name ?? 'Chapter $chNum';

      for (final shloka in chapter.shlokas) {
        final vNum = shloka.verseNumber ?? 0;
        if (vNum == 0) continue;

        final text = _searchableText(chName, shloka);
        final tokens = tokenize(text);
        if (tokens.isEmpty) continue;

        final termFreqs = <String, int>{};
        for (final token in tokens) {
          termFreqs[token] = (termFreqs[token] ?? 0) + 1;
        }

        for (final uniqueTerm in termFreqs.keys) {
          _docFreq[uniqueTerm] = (_docFreq[uniqueTerm] ?? 0) + 1;
        }

        final doc = _IndexedDoc(
          chapterNumber: chNum,
          chapterName: chName,
          shloka: shloka,
          length: tokens.length,
          termFreqs: termFreqs,
        );
        _docs.add(doc);
        _byRef['$chNum.$vNum'] = doc;
        totalLength += tokens.length;
      }
    }

    _avgDocLength = _docs.isEmpty ? 0 : totalLength / _docs.length;
  }

  /// Retrieves the top [topK] shlokas matching [query].
  List<RetrievedShloka> search(String query, {int topK = 5}) {
    if (!isIndexed || query.trim().isEmpty || topK <= 0) {
      return const <RetrievedShloka>[];
    }

    final exactRef = _extractVerseReference(query);
    final queryTokens = tokenize(query).toSet();
    final n = _docs.length;

    final results = <RetrievedShloka>[];

    for (final doc in _docs) {
      var score = 0.0;
      final matched = <String>[];

      for (final term in queryTokens) {
        final tf = doc.termFreqs[term];
        if (tf == null || tf == 0) continue;

        matched.add(term);
        final df = _docFreq[term] ?? 0;
        final idf = math.log(((n - df + 0.5) / (df + 0.5)) + 1.0);
        final denom = tf + k1 * (1.0 - b + b * (doc.length / _avgDocLength));
        score += idf * ((tf * (k1 + 1.0)) / denom);
      }

      // Boost exact chapter.verse references such as "2.47" or "chapter 2 verse 47".
      final docRef = '${doc.chapterNumber}.${doc.shloka.verseNumber ?? 0}';
      if (exactRef != null && docRef == exactRef) {
        score += 100.0;
      }

      if (score > 0) {
        results.add(
          RetrievedShloka(
            chapterNumber: doc.chapterNumber,
            chapterName: doc.chapterName,
            shloka: doc.shloka,
            score: score,
            matchedTerms: matched,
          ),
        );
      }
    }

    results.sort((a, b) => b.score.compareTo(a.score));
    return results.take(topK).toList(growable: false);
  }

  /// Looks up a shloka directly by `"chapter.verse"` (e.g. `"2.47"`).
  RetrievedShloka? getByReference(int chapterNumber, int verseNumber) {
    final doc = _byRef['$chapterNumber.$verseNumber'];
    if (doc == null) return null;
    return RetrievedShloka(
      chapterNumber: doc.chapterNumber,
      chapterName: doc.chapterName,
      shloka: doc.shloka,
      score: 100.0,
    );
  }

  /// Tokenizes English and Devanagari/Hindi text into normalized search terms.
  static List<String> tokenize(String input) {
    final normalized = input.toLowerCase();
    // Matches ASCII alphanumeric words or Devanagari/Unicode letter sequences.
    final matches = RegExp(r'[a-z0-9\u0900-\u097f]+').allMatches(normalized);
    final tokens = <String>[];
    for (final m in matches) {
      final token = m.group(0)!;
      if (token.length <= 1 || _stopWords.contains(token)) continue;
      tokens.add(token);
    }
    return tokens;
  }

  static String? _extractVerseReference(String query) {
    final shortRef = RegExp(r'\b(\d{1,2})\s*[.:]\s*(\d{1,2})\b').firstMatch(query);
    if (shortRef != null) {
      return '${int.parse(shortRef.group(1)!)}.${int.parse(shortRef.group(2)!)}';
    }
    final longRef = RegExp(
      r'chapter\s+(\d{1,2})\s*(?:,|and)?\s*(?:verse|shlok|shloka)\s+(\d{1,2})',
      caseSensitive: false,
    ).firstMatch(query);
    if (longRef != null) {
      return '${int.parse(longRef.group(1)!)}.${int.parse(longRef.group(2)!)}';
    }
    return null;
  }

  static String _searchableText(String chapterName, Shloka shloka) {
    final parts = <String?>[
      chapterName,
      shloka.meta,
      shloka.metahi,
      shloka.shlok,
      shloka.transliteration,
      shloka.englishmeaning,
      shloka.etsga,
      shloka.etssa,
      shloka.htsrsd,
      shloka.htstma,
      shloka.ecssa,
    ];
    return parts.where((p) => p != null && p.isNotEmpty).join(' ');
  }

  static const Set<String> _stopWords = <String>{
    'the',
    'and',
    'for',
    'that',
    'this',
    'with',
    'from',
    'what',
    'how',
    'why',
    'who',
    'when',
    'where',
    'which',
    'are',
    'was',
    'were',
    'will',
    'have',
    'has',
    'had',
    'not',
    'but',
    'you',
    'your',
    'about',
    'into',
    'does',
    'did',
    'can',
    'should',
    'would',
    'could',
    'gita',
    'bhagavad',
    // Common Hinglish filler words
    'kya',
    'kaun',
    'kaise',
    'kab',
    'kyun',
    'hai',
    'hain',
    'tha',
    'thi',
    'ko',
    'ka',
    'ki',
    'ke',
    'se',
    'mein',
    'me',
    'par',
    'aur',
    'batao',
    'samjhao',
  };
}

class _IndexedDoc {
  const _IndexedDoc({
    required this.chapterNumber,
    required this.chapterName,
    required this.shloka,
    required this.length,
    required this.termFreqs,
  });

  final int chapterNumber;
  final String chapterName;
  final Shloka shloka;
  final int length;
  final Map<String, int> termFreqs;
}
