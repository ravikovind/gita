import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gita/rag/services/rag_config.dart';

void main() {
  tearDown(RagConfig.resetDefaults);

  test('gita/rag_config.json is valid JSON matching RagConfig schema', () {
    final file = File('gita/rag_config.json');
    expect(file.existsSync(), isTrue);

    RagConfig.loadFromJsonString(file.readAsStringSync());
    expect(RagConfig.isLoaded, isTrue);
    expect(RagConfig.glossary['arjuna'], isNotEmpty);
    expect(RagConfig.synonyms['anger'], contains('krodha'));
    expect(RagConfig.hinglishMarkers, contains('kya'));
  });

  test('loadFromJsonString extends and overrides built-in defaults', () {
    RagConfig.loadFromJsonString('''
    {
      "version": 2,
      "glossary": {
        "Sanjaya": "Custom Sanjaya override",
        " Vidura ": "Vidura (विदुर): Wise half-brother of Dhritarashtra."
      },
      "synonyms": {
        "Peace": ["calm", "tranquil", "shanti"],
        "loneliness": ["solitude", "refuge", "self"]
      },
      "hinglish_markers": ["bataiye", "samjhaiye"]
    }
    ''');

    expect(RagConfig.isLoaded, isTrue);
    expect(RagConfig.glossary['sanjaya'], 'Custom Sanjaya override');
    expect(
      RagConfig.glossary['vidura'],
      'Vidura (विदुर): Wise half-brother of Dhritarashtra.',
    );
    expect(RagConfig.glossary['arjuna'], isNotEmpty);

    expect(RagConfig.synonyms['peace'], ['calm', 'tranquil', 'shanti']);
    expect(RagConfig.synonyms['loneliness'], ['solitude', 'refuge', 'self']);
    expect(RagConfig.synonyms['anger'], isNotEmpty);

    expect(RagConfig.hinglishMarkers, containsAll(['kya', 'bataiye', 'samjhaiye']));

    RagConfig.resetDefaults();
    expect(RagConfig.isLoaded, isFalse);
    expect(RagConfig.glossary.containsKey('vidura'), isFalse);
    expect(RagConfig.synonyms.containsKey('loneliness'), isFalse);
    expect(RagConfig.hinglishMarkers.contains('bataiye'), isFalse);
  });
}
