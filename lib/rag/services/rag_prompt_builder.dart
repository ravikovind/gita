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
        'Arjuna (अर्जुन / Partha / Kaunteya): A Pandava warrior prince and close friend/disciple of Lord Krishna. Overwhelmed by grief at fighting his own teachers and relatives at Kurukshetra, he seeks Krishna\'s counsel (BG 1.28-47, BG 2.7).',
    'krishna':
        'Lord Krishna (कृष्ण / Bhagavan): The Supreme Being and Arjuna\'s charioteer and spiritual teacher who delivers the Bhagavad Gita on the battlefield of Kurukshetra.',
    'keshava':
        'Keshava (केशव / Kesava): A sacred name of Lord Krishna, frequently used by Arjuna when addressing Krishna in the Gita.',
    'kesava':
        'Keshava (केशव / Kesava): A sacred name of Lord Krishna, frequently used by Arjuna when addressing Krishna in the Gita.',
    'madhava':
        'Madhava (माधव): A name of Lord Krishna, frequently used by Arjuna in the Bhagavad Gita.',
    'govinda':
        'Govinda (गोविन्द): A name of Lord Krishna, used by Arjuna in the Bhagavad Gita.',
    'partha':
        'Partha (पार्थ): A name of Arjuna ("son of Pritha/Kunti"), used by Lord Krishna when addressing Arjuna.',
    'sanjaya':
        'Sanjaya (सञ्जय): King Dhritarashtra\'s minister and charioteer, blessed with divine vision by sage Vyasa to narrate the Bhagavad Gita.',
    'dhritarashtra':
        'Dhritarashtra (धृतराष्ट्र): The blind king of Hastinapura and father of the Kauravas, to whom Sanjaya narrates the Bhagavad Gita (BG 1.1).',
    'kurukshetra':
        'Kurukshetra (कुरुक्षेत्र): The sacred battlefield (Dharmakshetra) where the Pandavas and Kauravas assembled and Lord Krishna spoke the Bhagavad Gita (BG 1.1).',
    'bhishma':
        'Bhishma (भीष्म): Grand-uncle of both the Pandavas and Kauravas and commander of the Kaurava army at the start of the war.',
    'drona':
        'Drona (द्रोणाचार्य): Royal teacher of archery and warfare to both the Pandavas and Kauravas, fighting on the Kaurava side.',
    'draupadi':
        'Draupadi (द्रौपदी): Daughter of King Drupada and queen/wife of the five Pandava brothers. The Gita mentions her five sons ("Draupadeyas") fighting on the Pandava side (BG 1.6, BG 1.18).',
    'duryodhana':
        'Duryodhana (दुर्योधन): Eldest son of King Dhritarashtra and leader of the Kauravas, whose refusal to yield the Pandavas\' kingdom led to the Kurukshetra war (BG 1.2).',
    'yudhishthira':
        'Yudhishthira (युधिष्ठिर): Eldest of the five Pandava brothers, renowned for righteousness (dharma), who blew the conch Anantavijaya (BG 1.16).',
    'bhima':
        'Bhima (भीम): Second of the five Pandava brothers, famed for immense strength, who blew the great conch Paundra (BG 1.15).',
    'abhimanyu':
        'Abhimanyu (अभिमन्यु / Saubhadra): Valiant young son of Arjuna and Subhadra fighting on the Pandava side (BG 1.6, BG 1.18).',
    'vyasa':
        'Vyasa (वेदव्यास): Great sage and author of the Mahabharata who granted Sanjaya divine vision to narrate the Bhagavad Gita (BG 18.75).',
    'karna':
        'Karna (कर्ण): Mighty warrior and loyal friend of Duryodhana fighting on the Kaurava side (BG 1.8).',
    'dharma':
        'Dharma (धर्म): Righteous duty, moral order, and one\'s true responsibility (svadharma) according to nature and stage of life.',
    'karma':
        'Karma (कर्म): Action or prescribed duty. Karma Yoga teaches performing one\'s duty selflessly without attachment to results (BG 2.47-48).',
    'nishkama':
        'Nishkama Karma (निष्काम कर्म): Selfless action performed as duty without craving or clinging to personal fruits/outcomes (BG 2.47, BG 3.19).',
    'bhakti':
        'Bhakti Yoga (भक्ति योग): The path of loving devotion, trust, and surrender to the Supreme Lord (BG 9.26, BG 12.2, BG 18.66).',
    'jnana':
        'Jnana Yoga (ज्ञान योग): The path of spiritual knowledge and discriminating wisdom between the eternal Self (Atman) and the temporary body/world.',
    'atman':
        'Atman (आत्मा): The eternal, unborn, indestructible Self within every living being, distinct from the physical body (BG 2.20-23).',
    'sthitaprajna':
        'Sthitaprajna (स्थितप्रज्ञ): A person of steady wisdom who stays calm and balanced in pleasure and pain, free from selfish desire and fear (BG 2.55-56).',
    'moksha':
        'Moksha (मोक्ष): Spiritual liberation from the cycle of birth, death, and suffering through knowledge, selfless action, and devotion.',
    'gunas':
        'Three Gunas (त्रिगुण): Sattva (harmony/purity/clarity), Rajas (passion/restless activity), and Tamas (inertia/darkness/ignorance) — qualities of material nature (Ch 14).',
    'sattva':
        'Sattva (सत्त्व): The guna of clarity, calmness, goodness, and wisdom.',
    'rajas':
        'Rajas (रजस्): The guna of passion, craving, restlessness, and driven activity.',
    'tamas':
        'Tamas (तमस्): The guna of inertia, lethargy, confusion, and ignorance.',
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
    for (final entry in _gitaGlossary.entries) {
      if (RegExp('\\b${entry.key}\\b').hasMatch(lower)) {
        facts.add(entry.value);
      }
    }
    return facts.toList(growable: false);
  }
}
