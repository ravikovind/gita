import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as path;

void main(List<String> args) {
  /// read gita folder

  final current = path.current;

  /// /optimizer -> /gita
  final gita = path.join(
      current.substring(0, current.lastIndexOf(path.separator)), 'gita');
  // print(gita);

  /// content of gita folder
  final content = Directory(gita).listSync().map((e) => e.path).toList();
  // print(content.length);
  final group = <int, (List<int>, List<String>)>{};
  for (final str in content) {
    final regexForChapter = RegExp(r'(\d+) \((\d+)\).json');
    final match = regexForChapter.firstMatch(str);
    if (match == null) {
      print('no match for $str');
      continue;
    }
    final chapter = int.tryParse('${match.group(1)}');
    final shloka = int.tryParse('${match.group(2)}');
    final name = str.substring(str.lastIndexOf(path.separator) + 1);
    if (chapter == null || shloka == null) {
      print('no match for $str');
      continue;
    }
    if (group.containsKey(chapter)) {
      group[chapter]?.$1.add(shloka);
      group[chapter]?.$2.add(name);
    } else {
      group[chapter] = ([shloka], [name]);
    }
  }

  final realGita = <Map<String, dynamic>>[];

  final chapters = File('$gita${path.separator}chapters.json');
  final contentOfChapters =
      List<Map<String, dynamic>>.from(jsonDecode(chapters.readAsStringSync()));

  group.forEach((key, value) {
    final chapter = key;
    final names = value.$2;
    final content = <Map<String, dynamic>>[];

    /// read all files and add to content

    for (final name in names) {
      final file = File(gita + path.separator + name);
      final data = file.readAsStringSync();
      content.add(jsonDecode(data));
    }

    var realContent = {
      ...contentOfChapters[chapter - 1],
      'shlokas': content,
    };

    realGita.add(realContent);
  });

  /// sort realGita
  
  realGita.sort((a, b) {
    final aChapter = int.tryParse('${a['chapter_number']}');
    final bChapter = int.tryParse('${b['chapter_number']}');
    if (aChapter == null || bChapter == null) {
      return 0;
    }
    return aChapter.compareTo(bChapter);
  });

  final file = File(
    path.join(current, 'gita.txt'),
  );

  /// create file if not exists
  if (!file.existsSync()) {
    file.createSync(recursive: true);
  }

  /// write to file
  file.writeAsStringSync(jsonEncode(realGita));
}
