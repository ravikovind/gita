import 'dart:convert' as convert;

import 'package:flutter/foundation.dart' as foundation;
import 'package:flutter/services.dart' show rootBundle;
import 'package:gita/data/models/chapter.dart';

/// [Service] class is used to load the data from the assets folder.
class Service {
  /// chapters : a list of chapters from Bhagavad Gita.
  /// path : 'gita/gita.json'
  /// returns : a list of [Chapter]s.
  /// throws : [Exception] if Chapters not found!

  Future<List<Chapter>> chapters() async {
    try {
      final result = await foundation.compute(
        _computeChapters,
        await rootBundle.loadString(
          'gita/gita.json',
        ),
      );
      return result;
    } on Exception catch (_) {
      throw Exception('Chapters not found!');
    }
  }

  List<Chapter> _computeChapters(String content) {
    final json = convert.jsonDecode(content) as List<dynamic>;
    if (json.isNotEmpty) {
      return json
          .map((e) => Chapter.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return <Chapter>[];
  }
}
