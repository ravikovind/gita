/// Result of [truncateAtSentence]: the text to show, and whether it had
/// to be cut (so callers can offer a "Read more" affordance).
class SentenceTruncation {
  const SentenceTruncation(this.text, this.truncated);
  final String text;
  final bool truncated;
}

/// Truncates [text] to at most [maxChars], cutting at the last complete
/// sentence (`.`, the Devanagari danda `।`, or `|`) within that budget
/// instead of chopping mid-sentence. Falls back to a hard cut with an
/// ellipsis only when no sentence boundary exists in the window.
SentenceTruncation truncateAtSentence(String text, {int maxChars = 220}) {
  final trimmed = text.trim();
  if (trimmed.length <= maxChars) {
    return SentenceTruncation(trimmed, false);
  }
  final window = trimmed.substring(0, maxChars);
  final lastStop = [
    window.lastIndexOf('.'),
    window.lastIndexOf('।'),
    window.lastIndexOf('|'),
  ].reduce((a, b) => b > a ? b : a);
  if (lastStop == -1) {
    return SentenceTruncation('${window.trimRight()}…', true);
  }
  return SentenceTruncation(window.substring(0, lastStop + 1).trim(), true);
}
