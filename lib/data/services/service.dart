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
    } on Exception catch (_) {
      throw Exception('Chapters not found!');
    }
  }

  List<Chapter> _computeChapters(List<String> contents) {
    final chaptersJson = convert.jsonDecode(contents[0]) as List<dynamic>;
    final shlokasJson = convert.jsonDecode(contents[1]) as List<dynamic>;
    final commentaryJson = convert.jsonDecode(contents[2]) as List<dynamic>;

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
}
