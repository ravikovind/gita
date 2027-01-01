import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gita/data/models/chapter.dart';
import 'package:gita/data/repositories/repository.dart';
import 'package:gita/data/services/service.dart';

void main() {
  group('Service.validateShape', () {
    test('accepts the real bundled gita/*.json assets', () {
      final chaptersJson =
          jsonDecode(File('gita/chapters.json').readAsStringSync())
              as List<dynamic>;
      final shlokasJson =
          jsonDecode(File('gita/shlokas.json').readAsStringSync())
              as List<dynamic>;
      final commentaryJson =
          jsonDecode(File('gita/commentary.json').readAsStringSync())
              as List<dynamic>;

      expect(
        () => Service.validateShape(chaptersJson, shlokasJson, commentaryJson),
        returnsNormally,
      );
    });

    test('rejects an empty chapters list', () {
      expect(
        () => Service.validateShape(const [], const [], const []),
        throwsFormatException,
      );
    });

    test('rejects a chapter with no matching shlokas entry', () {
      expect(
        () => Service.validateShape(
          [
            {'chapter_number': 1},
            {'chapter_number': 2},
          ],
          [
            {'chapter_number': 1, 'shlokas': []},
          ],
          const [],
        ),
        throwsFormatException,
      );
    });

    test('rejects a malformed shlokas entry missing chapter_number', () {
      expect(
        () => Service.validateShape(
          [
            {'chapter_number': 1},
          ],
          [
            {'shlokas': []},
          ],
          const [],
        ),
        throwsFormatException,
      );
    });
  });

  group('RepositoryImpl', () {
    test('delegates chapters() to the underlying Service', () async {
      final repository = RepositoryImpl(service: _FakeService());
      final chapters = await repository.chapters();
      expect(chapters, isEmpty);
    });
  });
}

class _FakeService implements Service {
  @override
  Future<List<Chapter>> chapters() async => <Chapter>[];
}
