import 'dart:convert' as convert;

import 'package:flutter/foundation.dart' as foundation;
import 'package:flutter/services.dart' show rootBundle;
import 'package:gita/data/models/chapter.dart';

/// [Service] class is used to load the data from the assets folder.
class Service {
  /// chapters : a list of chapters from Bhagavad Gita.
  /// paths : 'gita/chapters.json', 'gita/shlokas.json', 'gita/commentary.json'
  /// returns : a list of [Chapter]s.
  /// throws : [Exception] if Chapters not found!

  Future<List<Chapter>> chapters() async {
    try {
      final contents = await Future.wait([
        rootBundle.loadString('gita/chapters.json'),
        rootBundle.loadString('gita/shlokas.json'),
        rootBundle.loadString('gita/commentary.json'),
      ]);
      final result = await foundation.compute(_computeChapters, contents);
      return result;
    } catch (e, st) {
      // Preserve the real cause (bad JSON, missing/renamed asset, schema
      // drift) instead of masking it behind a generic message — the caller
      // (GitaBloc) reports this to Crashlytics and needs the original error.
      Error.throwWithStackTrace(
        Exception('Failed to load Gita chapters: $e'),
        st,
      );
    }
  }

  List<Chapter> _computeChapters(List<String> contents) {
    final chaptersJson = convert.jsonDecode(contents[0]) as List<dynamic>;
    final shlokasJson = convert.jsonDecode(contents[1]) as List<dynamic>;
    final commentaryJson = convert.jsonDecode(contents[2]) as List<dynamic>;

    Service.validateShape(chaptersJson, shlokasJson, commentaryJson);

    final shlokasByChapter = <int, List<dynamic>>{
      for (final ch in shlokasJson)
        ch['chapter_number'] as int: ch['shlokas'] as List<dynamic>,
    };
    final commentaryByChapter = <int, Map<int, Map<String, dynamic>>>{
      for (final ch in commentaryJson)
        ch['chapter_number'] as int: {
          for (final verse in (ch['shlokas'] as List<dynamic>))
            verse['verse_number'] as int: verse as Map<String, dynamic>,
        },
    };

    return chaptersJson.map((e) {
      final chapterMap = e as Map<String, dynamic>;
      final chapterNumber = chapterMap['chapter_number'] as int;
      final verses = shlokasByChapter[chapterNumber] ?? <dynamic>[];
      final commentaryByVerse = commentaryByChapter[chapterNumber] ?? {};

      chapterMap['shlokas'] = verses.map((verse) {
        final verseMap = verse as Map<String, dynamic>;
        final commentary = commentaryByVerse[verseMap['verse_number']];
        return commentary == null
            ? verseMap
            : {...verseMap, ...commentary};
      }).toList();

      return Chapter.fromJson(chapterMap);
    }).toList();
  }

  /// Validates the structural shape of the three bundled `gita/*.json`
  /// assets before they are merged into [Chapter] objects. A malformed edit
  /// to any of these files (renamed key, dropped chapter, wrong type) fails
  /// loudly here instead of silently shipping a chapter with zero verses.
  static void validateShape(
    List<dynamic> chaptersJson,
    List<dynamic> shlokasJson,
    List<dynamic> commentaryJson,
  ) {
    if (chaptersJson.isEmpty) {
      throw const FormatException('gita/chapters.json has no chapters.');
    }

    final shlokaChapterNumbers = <int>{};
    for (final ch in shlokasJson) {
      if (ch is! Map ||
          ch['chapter_number'] is! int ||
          ch['shlokas'] is! List) {
        throw FormatException(
          'gita/shlokas.json entry is missing chapter_number or shlokas: $ch',
        );
      }
      shlokaChapterNumbers.add(ch['chapter_number'] as int);
    }

    for (final ch in commentaryJson) {
      if (ch is! Map ||
          ch['chapter_number'] is! int ||
          ch['shlokas'] is! List) {
        throw FormatException(
          'gita/commentary.json entry is missing chapter_number or '
          'shlokas: $ch',
        );
      }
    }

    for (final e in chaptersJson) {
      if (e is! Map) {
        throw FormatException('gita/chapters.json entry is not an object: $e');
      }
      final chapterNumber = e['chapter_number'];
      if (chapterNumber is! int) {
        throw FormatException(
          'gita/chapters.json entry has a non-integer chapter_number: $e',
        );
      }
      if (!shlokaChapterNumbers.contains(chapterNumber)) {
        throw FormatException(
          'Chapter $chapterNumber has no matching entry in '
          'gita/shlokas.json — it would silently render with zero verses.',
        );
      }
    }
  }
}
