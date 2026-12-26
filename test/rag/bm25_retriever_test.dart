import 'package:flutter_test/flutter_test.dart';
import 'package:gita/data/models/chapter.dart';
import 'package:gita/data/models/shloka.dart';
import 'package:gita/rag/services/bm25_retriever.dart';
import 'package:gita/rag/services/rag_prompt_builder.dart';

void main() {
  final sampleChapters = <Chapter>[
    const Chapter(
      chapterNumber: 2,
      versesCount: 2,
      name: 'सांख्ययोग',
      translation: 'Sankhya Yoga',
      shlokas: <Shloka>[
        Shloka(
          verseNumber: 47,
          shlok: 'कर्मण्येवाधिकारस्ते मा फलेषु कदाचन।',
          etsga: '2.47 Your right is to work only, but never to its fruits.',
          htsrsd: 'कर्म करने में ही तेरा अधिकार है, फल में नहीं।',
        ),
        Shloka(
          verseNumber: 48,
          shlok: 'योगस्थः कुरु कर्माणि सङ्गं त्यक्त्वा धनञ्जय।',
          etsga: '2.48 Perform action being steadfast in Yoga, abandoning attachment.',
          htsrsd: 'आसक्ति त्यागकर समत्वभाव से कर्म करो।',
        ),
      ],
    ),
    const Chapter(
      chapterNumber: 18,
      versesCount: 1,
      name: 'मोक्षसंन्यासयोग',
      translation: 'Moksha Sannyasa Yoga',
      shlokas: <Shloka>[
        Shloka(
          verseNumber: 66,
          shlok: 'सर्वधर्मान्परित्यज्य मामेकं शरणं व्रज।',
          etsga: '18.66 Abandoning all duties, take refuge in Me alone.',
          htsrsd: 'सम्पूर्ण धर्मों को त्यागकर मेरी शरण में आ जा।',
        ),
      ],
    ),
  ];

  group('Bm25Retriever', () {
    late Bm25Retriever retriever;

    setUp(() {
      retriever = Bm25Retriever()..indexChapters(sampleChapters);
    });

    test('indexes all shlokas', () {
      expect(retriever.isIndexed, isTrue);
      expect(retriever.documentCount, 3);
    });

    test('ranks English keyword query accurately', () {
      final results = retriever.search('work fruits right');
      expect(results, isNotEmpty);
      expect(results.first.citation, 'BG 2.47');
    });

    test('supports Devanagari/Hindi queries', () {
      final results = retriever.search('आसक्ति समत्वभाव');
      expect(results, isNotEmpty);
      expect(results.first.citation, 'BG 2.48');
    });

    test('boosts exact verse references like 18.66 and chapter 2 verse 47', () {
      final shortRef = retriever.search('18.66');
      expect(shortRef, isNotEmpty);
      expect(shortRef.first.citation, 'BG 18.66');

      final longRef = retriever.search('chapter 2 verse 47');
      expect(longRef, isNotEmpty);
      expect(longRef.first.citation, 'BG 2.47');
    });

    test('looks up shloka directly by reference', () {
      final shloka = retriever.getByReference(2, 47);
      expect(shloka, isNotNull);
      expect(shloka!.citation, 'BG 2.47');
      expect(retriever.getByReference(99, 1), isNull);
    });
  });

  group('RagPromptBuilder', () {
    test('builds grounded prompt with citations and question', () {
      final retriever = Bm25Retriever()..indexChapters(sampleChapters);
      final retrieved = retriever.search('2.47', topK: 1);

      final prompt = RagPromptBuilder.buildPrompt(
        question: 'What is Karma Yoga?',
        retrieved: retrieved,
        languageCode: 'en',
      );

      expect(prompt, contains('[BG 2.47 • Sankhya Yoga]'));
      expect(prompt, contains('Your right is to work only'));
      expect(prompt, contains('What is Karma Yoga?'));
      expect(prompt, contains('Respond in clear English.'));
    });

    test('formats Hindi instruction when languageCode is hi', () {
      final prompt = RagPromptBuilder.buildPrompt(
        question: 'कर्म क्या है?',
        retrieved: const [],
        languageCode: 'hi',
      );

      expect(prompt, contains('Respond in Hindi (Devanagari script).'));
      expect(prompt, contains('None.'));
    });

    test('includes up to last 3 history turns in prompt', () {
      final prompt = RagPromptBuilder.buildPrompt(
        question: 'Explain more',
        retrieved: const [],
        history: const [
          (question: 'Q1', answer: 'A1'),
          (question: 'Q2', answer: 'A2'),
          (question: 'Q3', answer: 'A3'),
          (question: 'Q4', answer: 'A4'),
        ],
      );

      expect(prompt, isNot(contains('User: Q1')));
      expect(prompt, contains('User: Q2'));
      expect(prompt, contains('User: Q3'));
      expect(prompt, contains('User: Q4'));
    });
  });
}
