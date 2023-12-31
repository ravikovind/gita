import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:gita/data/models/chapter.dart';
import 'package:gita/data/models/shloka.dart';

/// [Service] class is used to load the data from the assets folder.
/// The [chapters] method loads the list of chapters from the chapters.json file.
/// The [sholka] method loads the shloka from the respective chapter file.
class Service {
  Future<List<Chapter>> chapters() async {
    final response = await rootBundle.loadString('gita/chapters.json');
    try {
      var chapters = await compute(_chaptersFromJson, response);
      return chapters;
    } catch (e) {
      return <Chapter>[];
    }
  }

  Future<Shloka> sholka(
    int ch,
    int sk,
  ) async {
    String path = "gita/$ch ($sk).json";
    try {
      final response = await rootBundle.loadString(path);
      final shloka = await compute(_shlokasFromJson, response);
      return shloka;
    } catch (e) {
      return const Shloka();
    }
  }

  List<Chapter> _chaptersFromJson(String str) {
    final jsonData = json.decode(str) as List<dynamic>;
    return List<Chapter>.from(
      jsonData.map(
        (dynamic item) => Chapter.fromJson(item as Map<String, dynamic>),
      ),
    );
  }

  Shloka _shlokasFromJson(String str) {
    final jsonData = json.decode(str) as Map<String, dynamic>;
    return Shloka.fromJson(jsonData);
  }
}
