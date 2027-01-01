import 'package:flutter_test/flutter_test.dart';
import 'package:gita/rag/services/rag_query_analyzer.dart';

void main() {
  group('RagQueryAnalyzer.detectQuestionLanguage', () {
    test('detects Devanagari as Hindi', () {
      expect(
        RagQueryAnalyzer.detectQuestionLanguage(
          'कर्म योग क्या है?',
          fallback: 'en',
        ),
        'hi',
      );
    });

    test('detects Hinglish via markers', () {
      expect(
        RagQueryAnalyzer.detectQuestionLanguage(
          'krodh kaise control kare',
          fallback: 'en',
        ),
        'hinglish',
      );
    });

    test('detects plain English', () {
      expect(
        RagQueryAnalyzer.detectQuestionLanguage(
          'How to control anger?',
          fallback: 'hi',
        ),
        'en',
      );
    });

    test('returns fallback when no alphabetic content', () {
      expect(
        RagQueryAnalyzer.detectQuestionLanguage('2.47', fallback: 'hi'),
        'hi',
      );
    });
  });

  group('RagQueryAnalyzer.looksLikeFollowUp', () {
    test('flags short pronoun continuations', () {
      expect(RagQueryAnalyzer.looksLikeFollowUp('explain that more'), isTrue);
    });

    test('rejects unrelated standalone questions', () {
      expect(RagQueryAnalyzer.looksLikeFollowUp('best pizza recipe'), isFalse);
    });

    test('rejects long questions even with a cue word', () {
      final long = '${List.filled(9, 'word').join(' ')} why';
      expect(RagQueryAnalyzer.looksLikeFollowUp(long), isFalse);
    });
  });

  group('RagQueryAnalyzer.isPersonLookup', () {
    test('matches "who is" questions', () {
      expect(RagQueryAnalyzer.isPersonLookup('Who is Karna?'), isTrue);
    });

    test('matches Hinglish "kaun hai"', () {
      expect(RagQueryAnalyzer.isPersonLookup('Vidura kaun hai'), isTrue);
    });

    test('does not match unrelated questions', () {
      expect(RagQueryAnalyzer.isPersonLookup('What is karma yoga?'), isFalse);
    });
  });
}
