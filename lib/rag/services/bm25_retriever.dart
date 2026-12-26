import 'dart:math' as math;

import 'package:gita/data/models/chapter.dart';
import 'package:gita/data/models/shloka.dart';
import 'package:gita/rag/models/retrieved_shloka.dart';

/// Pure-Dart field-weighted BM25 + concept-expansion + exact verse-reference
/// retriever over Bhagavad Gita chapters.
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

  /// Builds the in-memory field-weighted BM25 inverted index from [chapters].
  void indexChapters(List<Chapter> chapters) {
    _docs.clear();
    _docFreq.clear();
    _byRef.clear();

    var totalLength = 0.0;

    for (final chapter in chapters) {
      final chNum = chapter.chapterNumber ?? 0;
      if (chNum == 0) continue;
      final chName = chapter.translation ?? chapter.name ?? 'Chapter $chNum';
      final chMeaning = '${chapter.meaning?.en ?? ''} ${chapter.meaning?.hi ?? ''}';

      for (final shloka in chapter.shlokas) {
        final vNum = shloka.verseNumber ?? 0;
        if (vNum == 0) continue;

        final termWeights = <String, double>{};
        var docLength = 0.0;

        void addField(String? text, double weight) {
          if (text == null || text.isEmpty) return;
          final tokens = tokenize(text);
          for (final token in tokens) {
            termWeights[token] = (termWeights[token] ?? 0.0) + weight;
            final stem = _stem(token);
            if (stem != token) {
              termWeights[stem] = (termWeights[stem] ?? 0.0) + (weight * 0.7);
            }
          }
          docLength += tokens.length * weight;
        }

        // Core translations & metadata weighted highest for precision.
        addField('$chName $chMeaning ${shloka.meta ?? ''} ${shloka.metahi ?? ''}', 2.5);
        addField(shloka.etssa, 3.0);
        addField(shloka.etsga, 3.0);
        addField(shloka.htstma, 3.0);
        addField(shloka.htsrsd, 2.5);

        // Verse text, transliteration & word-by-word meanings.
        addField(shloka.shlok, 2.0);
        addField(shloka.transliteration, 2.0);
        addField(shloka.englishmeaning, 1.8);

        // High-signal commentaries at lower weight to prevent length domination.
        addField(_stripStub(shloka.ecssa), 0.7);
        addField(_stripStub(shloka.scetsga), 0.6);
        addField(_stripStub(shloka.hcsca), 0.6);

        if (termWeights.isEmpty) continue;

        for (final uniqueTerm in termWeights.keys) {
          _docFreq[uniqueTerm] = (_docFreq[uniqueTerm] ?? 0) + 1;
        }

        final doc = _IndexedDoc(
          chapterNumber: chNum,
          chapterName: chName,
          shloka: shloka,
          length: docLength,
          termWeights: termWeights,
        );
        _docs.add(doc);
        _byRef['$chNum.$vNum'] = doc;
        totalLength += docLength;
      }
    }

    _avgDocLength = _docs.isEmpty ? 0 : totalLength / _docs.length;
  }

  /// Retrieves the top [topK] shlokas matching [query].
  List<RetrievedShloka> search(String query, {int topK = 5}) {
    if (!isIndexed || query.trim().isEmpty || topK <= 0) {
      return const <RetrievedShloka>[];
    }

    final normalizedQuery = _normalizeDigits(query);
    final exactRef = _extractVerseReference(normalizedQuery);
    if (exactRef != null && _isPureVerseReference(normalizedQuery)) {
      final parts = exactRef.split('.');
      final exact = getByReference(int.parse(parts[0]), int.parse(parts[1]));
      if (exact != null) return <RetrievedShloka>[exact];
    }
    final baseTokens = tokenize(normalizedQuery).toSet();
    final expanded = _expandQuery(baseTokens);
    final n = _docs.length;

    final results = <RetrievedShloka>[];

    for (final doc in _docs) {
      var score = 0.0;
      final matched = <String>[];

      for (final entry in expanded.entries) {
        final term = entry.key;
        final qWeight = entry.value;
        final tf = doc.termWeights[term];
        if (tf == null || tf == 0) continue;

        if (baseTokens.contains(term) && !matched.contains(term)) {
          matched.add(term);
        }
        final df = _docFreq[term] ?? 0;
        final idf = math.log(((n - df + 0.5) / (df + 0.5)) + 1.0);
        final denom = tf + k1 * (1.0 - b + b * (doc.length / _avgDocLength));
        score += qWeight * idf * ((tf * (k1 + 1.0)) / denom);
      }

      // Boost exact chapter.verse references such as "2.47" or "adhyay 2 shlok 47".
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
    final normalized = _normalizeDigits(input).toLowerCase();
    final matches = RegExp(r'[a-z0-9\u0900-\u097f]+').allMatches(normalized);
    final tokens = <String>[];
    for (final m in matches) {
      final token = m.group(0)!;
      if (token.length <= 1 || _stopWords.contains(token)) continue;
      tokens.add(token);
    }
    return tokens;
  }

  static String _normalizeDigits(String input) {
    const devDigits = '०१२३४५६७८९';
    var out = input;
    for (var i = 0; i < devDigits.length; i++) {
      out = out.replaceAll(devDigits[i], '$i');
    }
    return out;
  }

  static String _stem(String token) {
    if (token.length <= 4 || RegExp(r'[\u0900-\u097f]').hasMatch(token)) {
      return token;
    }
    if (token.endsWith('ies') && token.length > 5) {
      return '${token.substring(0, token.length - 3)}y';
    }
    for (final suffix in const ['ments', 'ment', 'ness', 'tion', 'ing', 'ers', 'est', 'ed', 'es', 's']) {
      if (token.endsWith(suffix) && token.length - suffix.length >= 3) {
        return token.substring(0, token.length - suffix.length);
      }
    }
    return token;
  }

  static Map<String, double> _expandQuery(Set<String> baseTokens) {
    final weights = <String, double>{};
    for (final token in baseTokens) {
      weights[token] = 1.0;
      final stem = _stem(token);
      if (stem != token) {
        weights.putIfAbsent(stem, () => 0.75);
      }
      final synonyms = _conceptSynonyms[token] ?? _conceptSynonyms[stem];
      if (synonyms != null) {
        for (final syn in synonyms) {
          weights.putIfAbsent(syn, () => 0.55);
          final synStem = _stem(syn);
          if (synStem != syn) {
            weights.putIfAbsent(synStem, () => 0.4);
          }
        }
      }
    }
    return weights;
  }

  static String? _stripStub(String? text) {
    if (text == null || text.isEmpty) return null;
    final low = text.toLowerCase();
    if (low.contains('no commentary') ||
        low.contains('did not comment') ||
        low.contains('see comment under')) {
      return null;
    }
    return text.length > 900 ? text.substring(0, 900) : text;
  }

  static String? _extractVerseReference(String query) {
    final shortRef = RegExp(r'\b(\d{1,2})\s*[.:]\s*(\d{1,2})\b').firstMatch(query);
    if (shortRef != null) {
      final ch = int.parse(shortRef.group(1)!);
      final v = int.parse(shortRef.group(2)!);
      if (ch >= 1 && ch <= 18 && v >= 1 && v <= 78) return '$ch.$v';
    }
    final longRef = RegExp(
      r'(?:chapter|adhyay|अध्याय)\s+(\d{1,2})\s*(?:,|and|और)?\s*(?:verse|shlok|shloka|श्लोक)\s+(\d{1,2})',
      caseSensitive: false,
    ).firstMatch(query);
    if (longRef != null) {
      final ch = int.parse(longRef.group(1)!);
      final v = int.parse(longRef.group(2)!);
      if (ch >= 1 && ch <= 18 && v >= 1 && v <= 78) return '$ch.$v';
    }
    return null;
  }

  static bool _isPureVerseReference(String query) {
    final cleaned = query
        .toLowerCase()
        .replaceAll(
          RegExp(
            r'\b(bg|gita|bhagavad|chapter|verse|shlok|shloka|adhyay)\b|'
            r'(गीता|अध्याय|श्लोक)',
          ),
          ' ',
        )
        .replaceAll(RegExp(r'\d{1,2}\s*[.:]\s*\d{1,2}'), ' ')
        .replaceAll(RegExp(r'[\s,.:;!?-]+'), '');
    return cleaned.isEmpty;
  }

  /// Extracts a chapter-only reference (e.g. `"chapter 2"` or `"अध्याय 11"`).
  static int? extractChapterReference(String query) {
    final norm = _normalizeDigits(query);
    if (_extractVerseReference(norm) != null) return null;
    final match = RegExp(
      r'(?:chapter|adhyay|अध्याय)\s+(\d{1,2})\b',
      caseSensitive: false,
    ).firstMatch(norm);
    if (match == null) return null;
    final ch = int.parse(match.group(1)!);
    return (ch >= 1 && ch <= 18) ? ch : null;
  }

  /// Curated English, Hindi & Hinglish concept expansion for Gita retrieval.
  static const Map<String, List<String>> _conceptSynonyms = <String, List<String>>{
    'anxiety': ['peace', 'fear', 'mind', 'equanimity', 'calm', 'steady', 'worry', 'grief'],
    'anxious': ['peace', 'fear', 'mind', 'equanimity', 'calm', 'worry', 'grief'],
    'stress': ['peace', 'equanimity', 'mind', 'calm', 'attachment', 'fruits', 'detachment'],
    'stressed': ['peace', 'equanimity', 'mind', 'calm', 'attachment', 'fruits'],
    'depression': ['grief', 'sorrow', 'despair', 'delusion', 'arise', 'steady', 'peace'],
    'depressed': ['grief', 'sorrow', 'despair', 'delusion', 'peace'],
    'sad': ['grief', 'sorrow', 'lament', 'peace', 'equanimity'],
    'fear': ['fearless', 'abhaya', 'courage', 'death', 'refuge'],
    'dar': ['fear', 'fearless', 'courage', 'refuge', 'भय'],
    'anger': ['wrath', 'krodha', 'desire', 'lust', 'delusion', 'mind', 'क्रोध'],
    'angry': ['wrath', 'krodha', 'anger', 'desire', 'mind', 'क्रोध'],
    'krodh': ['anger', 'wrath', 'krodha', 'desire', 'क्रोध'],
    'gussa': ['anger', 'wrath', 'krodha', 'क्रोध'],
    'work': ['action', 'duty', 'karma', 'fruits', 'results', 'कर्म'],
    'job': ['action', 'duty', 'karma', 'fruits', 'swadharma'],
    'karma': ['action', 'duty', 'fruits', 'work', 'results', 'कर्म'],
    'duty': ['dharma', 'swadharma', 'action', 'prescribed', 'karma', 'धर्म'],
    'dharma': ['duty', 'righteousness', 'swadharma', 'धर्म'],
    'results': ['fruits', 'attachment', 'desire', 'action', 'karma'],
    'fail': ['success', 'failure', 'equanimity', 'fruits', 'attachment'],
    'failure': ['success', 'equanimity', 'fruits', 'detachment', 'steady'],
    'focus': ['mind', 'meditation', 'yoga', 'practice', 'restless', 'detachment'],
    'meditation': ['dhyana', 'yoga', 'mind', 'concentration', 'steady', 'ध्यान'],
    'mind': ['manas', 'restless', 'practice', 'detachment', 'control', 'steady', 'मन'],
    'man': ['mind', 'manas', 'restless', 'control', 'मन'],
    'soul': ['atman', 'self', 'eternal', 'unborn', 'indestructible', 'body', 'आत्मा'],
    'atma': ['soul', 'atman', 'self', 'eternal', 'आत्मा'],
    'death': ['soul', 'atman', 'body', 'birth', 'eternal', 'grieve', 'मृत्यु'],
    'mrityu': ['death', 'soul', 'atman', 'eternal', 'मृत्यु'],
    'peace': ['shanti', 'equanimity', 'desireless', 'steady', 'happiness', 'शांति'],
    'shanti': ['peace', 'equanimity', 'calm', 'शांति'],
    'devotion': ['bhakti', 'surrender', 'love', 'worship', 'refuge', 'भक्ति'],
    'bhakti': ['devotion', 'surrender', 'love', 'worship', 'refuge', 'भक्ति'],
    'surrender': ['refuge', 'sharan', 'abandon', 'devotion', 'bhakti', 'शरण'],
    'sharan': ['surrender', 'refuge', 'abandon', 'शरण'],
    'desire': ['kama', 'lust', 'attachment', 'anger', 'greed', 'वासना'],
    'attachment': ['desire', 'bondage', 'fruits', 'equanimity', 'detachment', 'आसक्ति'],
    'love': ['devotion', 'bhakti', 'dear', 'friend', 'compassion', 'प्रेम'],
    'happiness': ['joy', 'bliss', 'peace', 'contentment', 'sukha', 'आनंद'],
    'sukha': ['happiness', 'joy', 'peace', 'pleasure', 'सुख'],
    'dukh': ['sorrow', 'grief', 'suffering', 'pain', 'दुःख'],
    'knowledge': ['jnana', 'wisdom', 'intellect', 'truth', 'self', 'ज्ञान'],
    'jnana': ['knowledge', 'wisdom', 'intellect', 'truth', 'ज्ञान'],
    'gyan': ['knowledge', 'wisdom', 'jnana', 'ज्ञान'],
    'ego': ['ahankara', 'pride', 'doer', 'humility', 'अहंकार'],
    'ahankar': ['ego', 'pride', 'ahankara', 'doer', 'अहंकार'],
    'moksha': ['liberation', 'freedom', 'birth', 'death', 'supreme', 'मोक्ष'],
    'sthitaprajna': [
      'sthitaprajnasya',
      'sthitadhih',
      'steady',
      'wisdom',
      'prajna',
      'स्थितप्रज्ञ',
    ],
  };

  static const Set<String> _stopWords = <String>{
    'to',
    'of',
    'in',
    'on',
    'at',
    'by',
    'is',
    'it',
    'as',
    'or',
    'an',
    'be',
    'do',
    'if',
    'so',
    'we',
    'he',
    'am',
    'us',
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
    'my',
    'our',
    'his',
    'her',
    'its',
    'they',
    'them',
    'their',
    'very',
    'just',
    'also',
    'best',
    'good',
    'great',
    'want',
    'need',
    'make',
    'get',
    'like',
    'know',
    'really',
    'some',
    'any',
    'more',
    'much',
    'many',
    'here',
    'there',
    'then',
    'than',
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
    'shrimad',
    'srimad',
    'say',
    'says',
    'said',
    'tell',
    'explain',
    'please',
    'give',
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
    'kare',
    'karu',
    'karna',
    'mera',
    'meri',
    'mere',
    'liye',
    // Common Hindi filler words
    'क्या',
    'कौन',
    'कैसे',
    'कब',
    'क्यों',
    'है',
    'हैं',
    'था',
    'थी',
    'थे',
    'को',
    'का',
    'की',
    'के',
    'से',
    'में',
    'पर',
    'और',
    'बताओ',
    'बताएं',
    'समझाओ',
    'गीता',
  };
}

class _IndexedDoc {
  const _IndexedDoc({
    required this.chapterNumber,
    required this.chapterName,
    required this.shloka,
    required this.length,
    required this.termWeights,
  });

  final int chapterNumber;
  final String chapterName;
  final Shloka shloka;
  final double length;
  final Map<String, double> termWeights;
}
