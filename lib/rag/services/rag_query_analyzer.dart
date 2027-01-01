import 'package:gita/rag/services/rag_config.dart';

/// Pure, stateless heuristics for classifying a user's RAG question:
/// language detection, follow-up detection, and "who is X" person lookups.
///
/// Extracted out of `RagBloc` so these rules can be unit-tested and read in
/// isolation from session/cache/model-lifecycle plumbing.
class RagQueryAnalyzer {
  const RagQueryAnalyzer._();

  /// Detects the likely input language of [question]: `'hi'` (Devanagari
  /// script), `'hinglish'` (Latin-script Hindi), `'en'`, or [fallback] when
  /// the question has no alphabetic content to classify.
  static String detectQuestionLanguage(
    String question, {
    required String fallback,
  }) {
    if (RegExp(r'[\u0900-\u097f]').hasMatch(question)) {
      return 'hi';
    }
    if (RegExp(r'[a-zA-Z]').hasMatch(question)) {
      final words = RegExp(r'[a-z]+')
          .allMatches(question.toLowerCase())
          .map((m) => m.group(0)!)
          .toList();
      final hits = words.where(RagConfig.hinglishMarkers.contains).length;
      if (hits >= 2 || (hits == 1 && words.length <= 4)) {
        return 'hinglish';
      }
      return 'en';
    }
    return fallback;
  }

  /// Whether [question] looks like a follow-up to the previous turn (short,
  /// with an explicit pronoun/continuation cue) rather than a new standalone
  /// topic that should never inherit old conversation history.
  static bool looksLikeFollowUp(String question) {
    final words = question.trim().split(RegExp(r'\s+'));
    if (words.length > 8) return false;
    final low = question.toLowerCase();
    return RegExp(
      r'\b(that|this|it|they|them|he|she|more|else|again|simply|simple|'
      r'example|detail|elaborate|explain|meaning|why|how\s+so|what\s+about|'
      r'iska|uska|isse|usse|aur|phir|samjhao|matlab|fir)\b',
    ).hasMatch(low);
  }

  /// Whether [question] is a "who is X" / "tell me about X" person lookup,
  /// which should prefer deterministic glossary facts over LLM generation.
  static bool isPersonLookup(String question) {
    final lower = question.trim().toLowerCase();
    return RegExp(
      r'^(?:who\s+(?:is|was)\b|tell\s+me\s+about\b|about\b)|'
      r'\b(?:kaun|kon)\s+(?:hai|tha|the)\b|कौन\s+(?:है|हैं|था|थे)',
      caseSensitive: false,
    ).hasMatch(lower);
  }
}
