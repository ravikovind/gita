import 'package:gita/rag/models/retrieved_shloka.dart';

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
      '2. Never copy-paste raw verse text or list verses at the end—cite them inline like (BG 2.47).\n'
      '3. Rely ONLY on Verified Facts and Retrieved Verses below. Never guess or invent meanings for Sanskrit words, names, or relationships.\n'
      '4. Use Recent Conversation to understand follow-up questions.\n'
      '5. Always match the language of the Current Question (English if English, Hindi Devanagari if Hindi, or Hinglish if asked in Hinglish).\n'
      '6. If the facts/verses do not answer the question, state clearly what is known from them and do not fabricate details.';

  static const Map<String, String> _gitaGlossary = <String, String>{
    'arjuna':
        'Arjuna (अर्जुन / Partha / Kaunteya): A Pandava warrior prince and close friend/disciple of Lord Krishna. Overwhelmed by grief at fighting his own teachers and relatives on the battlefield of Kurukshetra, he seeks Krishna\'s counsel (BG 1.28-47, BG 2.7).',
    'krishna':
        'Lord Krishna (कृष्ण / Bhagavan): The Supreme Being and Arjuna\'s charioteer and spiritual teacher who delivers the Bhagavad Gita on the battlefield of Kurukshetra.',
    'keshava':
        'Keshava (केशव / Kesava): A sacred name of Lord Krishna (meaning "slayer of the demon Keshi" or "having fine hair"), frequently used by Arjuna when addressing Krishna in the Gita.',
    'kesava':
        'Keshava (केशव / Kesava): A sacred name of Lord Krishna (meaning "slayer of the demon Keshi" or "having fine hair"), frequently used by Arjuna when addressing Krishna in the Gita.',
    'madhava':
        'Madhava (माधव): A name of Lord Krishna, frequently used by Arjuna when addressing him in the Bhagavad Gita.',
    'govinda':
        'Govinda (गोविन्द): A name of Lord Krishna, used by Arjuna when addressing him in the Bhagavad Gita.',
    'partha':
        'Partha (पार्थ): A name of Arjuna ("son of Pritha/Kunti"), used by Lord Krishna when addressing Arjuna.',
    'sanjaya':
        'Sanjaya (सञ्जय): King Dhritarashtra\'s minister and charioteer, blessed with divine vision by sage Vyasa to narrate the events and teachings of the Bhagavad Gita.',
    'dhritarashtra':
        'Dhritarashtra (धृतराष्ट्र): The blind king of Hastinapura and father of the Kauravas, to whom Sanjaya narrates the Bhagavad Gita (BG 1.1).',
    'kurukshetra':
        'Kurukshetra (कुरुक्षेत्र): The sacred battlefield (Dharmakshetra) where the Pandavas and Kauravas assembled and Lord Krishna spoke the Bhagavad Gita to Arjuna (BG 1.1).',
  };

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
      RagAnswerStyle.concise => 'Length: 3-4 clear sentences.',
      RagAnswerStyle.simple =>
        'Style: Warm, beginner-friendly explanation with one practical takeaway.',
      RagAnswerStyle.detailed =>
        'Style: Thoughtful explanation connecting the relevant teachings in 5-7 sentences.',
    };

    final buffer = StringBuffer();
    if (disableThinking) {
      buffer.writeln('/no_think');
    }
    buffer
      ..writeln(systemInstruction)
      ..writeln(styleInstruction)
      ..writeln(
        languageCode == 'hi'
            ? 'Language: Respond in Hindi (Devanagari script).'
            : 'Language: Respond in clear English.',
      );

    final matchedFacts = _matchGlossaryFacts(question);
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
      for (final item in retrieved) {
        final s = item.shloka;
        final translation = (languageCode == 'hi'
                ? (s.htsrsd ?? s.htstma ?? s.etsga ?? '')
                : (s.etsga ?? s.etssa ?? s.englishmeaning ?? ''))
            .trim();
        final compact = translation.length > 260
            ? '${translation.substring(0, 260)}...'
            : translation;
        buffer.writeln('[${item.citation}] $compact');
      }
    }

    buffer
      ..writeln()
      ..writeln('Current Question: ${question.trim()}')
      ..writeln('Answer:');

    return buffer.toString();
  }

  static List<String> _matchGlossaryFacts(String question) {
    final lower = question.toLowerCase();
    final facts = <String>{};
    for (final entry in _gitaGlossary.entries) {
      if (RegExp('\\b${entry.key}\\b').hasMatch(lower)) {
        facts.add(entry.value);
      }
    }
    return facts.toList(growable: false);
  }
}
