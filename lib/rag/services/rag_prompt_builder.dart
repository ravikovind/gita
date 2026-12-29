import 'package:gita/rag/models/retrieved_shloka.dart';
import 'package:gita/rag/services/rag_config.dart';

enum RagAnswerStyle {
  concise('Concise'),
  simple('Simple'),
  detailed('Detailed');

  const RagAnswerStyle(this.label);
  final String label;
}

typedef RagHistoryTurn = ({String question, String answer});

/// Builds grounded, conversation-aware prompts for small local LLMs.
class RagPromptBuilder {
  const RagPromptBuilder._();

  static const String systemInstruction =
      'You are a factual, respectful guide for the Srimad Bhagavad Gita. '
      'Rules:\n'
      '1. Answer in plain, natural prose (no markdown bold/headings, no "---" dividers, no closing filler like "Let me know...").\n'
      '2. Never copy-paste raw verse text or list verses at the end—cite ONLY the exact retrieved [BG chapter.verse] tags inline.\n'
      '3. Copy definitions and relationships accurately from Verified Facts and Retrieved Verses below—never alter or invent family relationships, Sanskrit meanings, or names.\n'
      '4. Use Recent Conversation to understand follow-up questions.\n'
      '5. Always match the language of the Current Question (English if English, Hindi Devanagari if Hindi, or Hinglish if asked in Hinglish).\n'
      '6. If the Current Question is unrelated to the Bhagavad Gita (cooking, recipes, coding, sports, weather, news), reply ONLY with: "I can only answer questions about the Srimad Bhagavad Gita." Never answer from outside knowledge.';

  /// Formats [history] (last 3 turns), [retrieved] shlokas, and [question]
  /// into a compact, well-structured prompt for 0.3B-2B local models.
  static String buildPrompt({
    required String question,
    required List<RetrievedShloka> retrieved,
    List<RagHistoryTurn> history = const <RagHistoryTurn>[],
    String languageCode = 'en',
    bool disableThinking = false,
    RagAnswerStyle style = RagAnswerStyle.concise,
  }) {
    final styleInstruction = switch (style) {
      RagAnswerStyle.concise => 'Length: 4-6 clear sentences.',
      RagAnswerStyle.simple =>
        'Style: Warm, beginner-friendly explanation with one practical takeaway.',
      RagAnswerStyle.detailed =>
        'Style: Thoughtful explanation connecting the relevant teachings in 6-9 sentences.',
    };

    final languageInstruction = switch (languageCode) {
      'hi' => 'Language: Respond in Hindi (Devanagari script).',
      'hinglish' =>
        'Language: Respond in natural Hinglish (Hindi written in Roman/English letters).',
      _ => 'Language: Respond in clear English.',
    };

    final buffer = StringBuffer();
    if (disableThinking) {
      buffer.writeln('/no_think');
    }
    buffer
      ..writeln(systemInstruction)
      ..writeln(styleInstruction)
      ..writeln(languageInstruction);

    final matchedFacts = matchGlossaryFacts(question);
    if (matchedFacts.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('Verified Facts:');
      for (final fact in matchedFacts) {
        buffer.writeln('- $fact');
      }
    }

    final recentHistory = history.length > 3
        ? history.sublist(history.length - 3)
        : history;
    if (recentHistory.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('Recent Conversation:');
      for (final turn in recentHistory) {
        final q = turn.question.trim();
        final a = turn.answer.trim();
        final shortA = a.length > 180 ? '${a.substring(0, 180)}...' : a;
        buffer
          ..writeln('User: $q')
          ..writeln('Assistant: $shortA');
      }
    }

    buffer
      ..writeln()
      ..writeln('Retrieved Verses:');

    if (retrieved.isEmpty) {
      buffer.writeln('None.');
    } else {
      final useHindi = languageCode == 'hi';
      for (final item in retrieved) {
        final s = item.shloka;
        final translation = (useHindi
                ? (s.htstma ?? s.htsrsd ?? s.etssa ?? s.etsga ?? '')
                : (s.etssa ?? s.etsga ?? s.englishmeaning ?? ''))
            .trim();
        final compact = translation.length > 340
            ? '${translation.substring(0, 340)}...'
            : translation;
        buffer.writeln('[${item.citation} • ${item.chapterName}] $compact');
      }
    }

    buffer
      ..writeln()
      ..writeln('Current Question: ${question.trim()}')
      ..writeln('Answer:');

    return buffer.toString();
  }

  /// Returns verified Gita character/concept facts matching words in [question].
  static List<String> matchGlossaryFacts(String question) {
    final lower = question.toLowerCase();
    final facts = <String>{};
    for (final entry in RagConfig.glossary.entries) {
      if (RegExp('\\b${RegExp.escape(entry.key)}\\b').hasMatch(lower)) {
        facts.add(entry.value);
      }
    }
    return facts.toList(growable: false);
  }
}
