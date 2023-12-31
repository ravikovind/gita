import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:gita/data/models/chapter.dart';

/// [Service] class is used to load the data from the assets folder.
/// The [chapters] method loads the list of chapters from the chapters.json file.
class Service {
  Future<List<Chapter>> chapters() async {
    final response = await rootBundle.loadString('gita/gita.json');
    try {
      var chapters = await compute(_chaptersFromJson, response);
      return chapters;
    } catch (e) {
      return <Chapter>[];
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
}
