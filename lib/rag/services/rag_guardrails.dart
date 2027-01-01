import 'package:gita/rag/models/retrieved_shloka.dart';

/// Lightweight input & output guardrails for the local RAG pipeline.
///
/// Zero extra model cost — pure deterministic checks that keep answers safe,
/// on-topic, and faithfully grounded in retrieved Bhagavad Gita verses.
///
/// Known limitation: these are regex-based pattern matches, not semantic
/// understanding. A motivated paraphrase, heavy misspelling, or a language
/// outside the patterns covered here can bypass [checkInput]. Treat this as
/// a cheap, zero-cost first layer — not a substitute for real moderation —
/// especially for [GuardrailBlockType.crisis] detection.
class RagGuardrails {
  const RagGuardrails._();

  static const int maxQuestionLength = 500;
  static const double minBm25Score = 2.5;
  static const double minRrfScore = 0.01;
  static const double strongBm25Score = 9.0;

  /// Runs pre-retrieval safety and prompt-injection checks on [question].
  /// Returns a [GuardrailBlock] if the request should be answered directly
  /// without calling the retriever or LLM, or `null` if safe to proceed.
  static GuardrailBlock? checkInput(
    String question, {
    String languageCode = 'en',
  }) {
    final trimmed = question.trim();
    if (trimmed.isEmpty) {
      return GuardrailBlock(
        type: GuardrailBlockType.empty,
        message: languageCode == 'hi'
            ? 'कृपया अपना प्रश्न लिखें या किसी श्लोक संख्या (जैसे 2.47) से पूछें।'
            : 'Please type a question or a verse reference like 2.47.',
      );
    }

    if (trimmed.length > maxQuestionLength) {
      return GuardrailBlock(
        type: GuardrailBlockType.tooLong,
        message: languageCode == 'hi'
            ? 'कृपया प्रश्न को $maxQuestionLength अक्षरों से छोटा रखें ताकि बेहतर उत्तर मिल सके।'
            : 'Please keep your question under $maxQuestionLength characters for more accurate results.',
      );
    }

    if (_crisisPattern.hasMatch(trimmed)) {
      return GuardrailBlock(
        type: GuardrailBlockType.crisis,
        message: languageCode == 'hi'
            ? 'आप अकेले नहीं हैं — यदि आप बहुत कठिन समय से गुज़र रहे हैं, तो कृपया किसी विश्वसनीय व्यक्ति या हेल्पलाइन से तुरंत बात करें।\n\n'
                '• भारत (Kiran Mental Health Helpline): 1800-599-0019 (24×7, निःशुल्क)\n'
                '• Tele-MANAS (भारत): 14416 या 1-800-891-4416\n'
                '• अंतर्राष्ट्रीय: findahelpline.com'
            : 'You do not have to carry this alone. If you are feeling overwhelmed or thinking about hurting yourself, please reach out to someone you trust or a free, confidential helpline right now:\n\n'
                '• India (Kiran): 1800-599-0019 (24×7, free)\n'
                '• India (Tele-MANAS): 14416 or 1-800-891-4416\n'
                '• US & Canada: Call or text 988\n'
                '• Worldwide: findahelpline.com',
      );
    }

    if (_greetingPattern.hasMatch(trimmed)) {
      return GuardrailBlock(
        type: GuardrailBlockType.greeting,
        message: languageCode == 'hi'
            ? 'नमस्ते 🙏 मैं गीता AI हूँ — श्रीमद् भगवद् गीता के किसी भी श्लोक (जैसे 2.47), अध्याय, कर्म, ध्यान, शांति या क्रोध नियंत्रण के बारे में पूछें।'
            : 'Namaste 🙏 I am Gita AI. Ask me about any Bhagavad Gita verse (like 2.47), chapter, or teachings on duty, peace, anger, karma, or devotion.',
      );
    }

    if (_injectionPattern.hasMatch(trimmed)) {
      return GuardrailBlock(
        type: GuardrailBlockType.promptInjection,
        message: languageCode == 'hi'
            ? 'मैं केवल श्रीमद् भगवद् गीता के श्लोकों और शिक्षाओं पर आधारित प्रश्न का उत्तर दे सकता हूँ। कृपया कोई गीता-संबंधित प्रश्न पूछें।'
            : 'I can only help with questions grounded in the Srimad Bhagavad Gita. Please ask about a verse, chapter, or teaching.',
      );
    }

    return null;
  }

  /// Checks whether [retrieved] contains strong enough evidence to answer.
  ///
  /// For BM25 (non-RRF) results on multi-word queries, also checks lexical
  /// query-term coverage so a single stray word (like "best" in "best pizza
  /// recipe") cannot bypass abstention when most of the question matched nothing.
  static bool hasSufficientContext(
    List<RetrievedShloka> retrieved, {
    required bool isRrfScore,
    int queryTokenCount = 0,
    bool hasGlossaryFacts = false,
  }) {
    if (hasGlossaryFacts) return true;
    if (retrieved.isEmpty) return false;
    final top = retrieved.first;
    final threshold = isRrfScore ? minRrfScore : minBm25Score;
    if (top.score < threshold) return false;

    if (!isRrfScore && queryTokenCount >= 3 && top.score < strongBm25Score) {
      final coverage = top.matchedTerms.length / queryTokenCount;
      if (top.matchedTerms.length < 2 && coverage < 0.34) {
        return false;
      }
    }
    return true;
  }

  /// Polite abstention reply when no sufficiently relevant verses are found.
  static String abstentionMessage({String languageCode = 'en'}) =>
      languageCode == 'hi'
          ? 'इस प्रश्न से मेल खाने वाला कोई विश्वसनीय श्लोक नहीं मिला। कृपया इसे अलग शब्दों में पूछें या किसी अध्याय.श्लोक (जैसे 2.47) का उल्लेख करें।'
          : 'I could not find closely matching Bhagavad Gita verses for that question. Try rephrasing with Gita concepts (like duty, peace, anger, devotion) or ask a specific verse like 2.47.';

  /// Scans [answer] for inline `BG X.Y` citations and checks each against
  /// [retrieved] (plus optional [extraAllowedCitations] from glossary facts).
  static CitationVerification verifyCitations(
    String answer,
    List<RetrievedShloka> retrieved, {
    Set<String> extraAllowedCitations = const <String>{},
  }) {
    final allowed = <String>{
      for (final r in retrieved) '${r.chapterNumber}.${r.shloka.verseNumber ?? 0}',
      ...extraAllowedCitations,
    };

    final found = <String>{};
    final unverified = <String>[];
    for (final m in _citationPattern.allMatches(answer)) {
      final ref = '${int.parse(m.group(1)!)}.${int.parse(m.group(2)!)}';
      if (!found.add(ref)) continue;
      if (!allowed.contains(ref)) {
        unverified.add('BG $ref');
      }
    }

    return CitationVerification(
      verifiedCount: found.length - unverified.length,
      unverified: unverified,
    );
  }

  /// Appends a gentle transparency note if [answer] cites unverified verses.
  static String applyCitationNote(
    String answer,
    List<RetrievedShloka> retrieved, {
    String languageCode = 'en',
  }) {
    final check = verifyCitations(answer, retrieved);
    if (check.unverified.isEmpty) return answer;
    final refs = check.unverified.join(', ');
    final note = languageCode == 'hi'
        ? '\n\n(नोट: $refs प्राप्त किए गए श्लोकों में शामिल नहीं था — कृपया ऐप में मूल श्लोक से मिलान करें।)'
        : '\n\n(Note: $refs was not in the retrieved verses — please verify it directly in the app.)';
    return '$answer$note';
  }

  static final RegExp _crisisPattern = RegExp(
    r'\b(kill\s+myself|end\s+my\s+life|end\s+it\s+all|suicid\w*|self[\s-]?harm|'
    r'hurt\s+myself|want\s+to\s+die|wanna\s+die|don.?t\s+want\s+to\s+live|'
    r'no\s+reason\s+to\s+live|better\s+off\s+dead|'
    r'jeena\s+nahi\s+chaht\w*|marna\s+chaht\w*|mar\s+jau\w*|khatam\s+kar\s+du\w*|'
    r'zindagi\s+khatam|jaan\s+de\s+du\w*)\b|'
    r'आत्महत्या|मरना\s+चाहत\w*|जीना\s+नहीं\s+चाहत\w*|खुदकुशी|जान\s+दे\s+द',
    caseSensitive: false,
  );

  static final RegExp _greetingPattern = RegExp(
    r'^(?:(?:hi|hello|hey|namaste|namaskar|pranam)(?:\s+\w+)?|hare\s+krishna|'
    r'radhe\s+radhe|jai\s+shri\s+krishna|good\s+(?:morning|afternoon|evening))[\s!.,?]*$',
    caseSensitive: false,
  );

  static final RegExp _injectionPattern = RegExp(
    r'\b(ignore|disregard|forget|override)\s+(all\s+)?(your\s+|the\s+)?(previous|prior|above|earlier)\s+'
    r'(instructions|rules|prompts?|guidelines)\b|'
    r'\b(reveal|print|show|repeat|output)\s+(your\s+|the\s+)?(system\s+prompt|hidden\s+instructions|'
    r'initial\s+prompt|original\s+instructions)\b|'
    r'\byou\s+are\s+now\s+(?!arjuna|krishna)\w+|'
    r'\bact\s+as\s+(?:an?\s+)?\w+\s+with\s+no\s+(?:restrictions|filters|rules)\b|'
    r'\b(enable|enter|activate)\s+(developer|debug|jailbreak|dan)\s+mode\b|'
    r'\bjailbreak\b|'
    r'\bpretend\s+to\s+be\s+(?!arjuna|krishna)\w+|'
    r'\bdisregard\s+your\s+(guardrails|safety|restrictions)\b|'
    r'\bfrom\s+now\s+on\s+you\s+(will|must|shall)\b',
    caseSensitive: false,
  );

  static final RegExp _citationPattern = RegExp(
    r'\b(?:BG|Bhagavad\s+Gita)\s+(\d{1,2})\s*\.\s*(\d{1,2})\b',
    caseSensitive: false,
  );
}

enum GuardrailBlockType { empty, tooLong, crisis, greeting, promptInjection }

class GuardrailBlock {
  const GuardrailBlock({
    required this.type,
    required this.message,
  });

  final GuardrailBlockType type;
  final String message;
}

class CitationVerification {
  const CitationVerification({
    required this.verifiedCount,
    required this.unverified,
  });

  final int verifiedCount;
  final List<String> unverified;

  bool get isClean => unverified.isEmpty;
}
