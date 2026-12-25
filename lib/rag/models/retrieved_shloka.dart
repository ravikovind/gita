import 'package:equatable/equatable.dart';
import 'package:gita/data/models/shloka.dart';

/// Represents a single shloka returned by the local RAG retriever.
class RetrievedShloka extends Equatable {
  const RetrievedShloka({
    required this.chapterNumber,
    required this.chapterName,
    required this.shloka,
    required this.score,
    this.matchedTerms = const <String>[],
  });

  /// 1-based chapter number (1..18).
  final int chapterNumber;

  /// Chapter title/name for display and prompt context.
  final String chapterName;

  /// Matched shloka data.
  final Shloka shloka;

  /// Relevance score (higher is more relevant).
  final double score;

  /// Query terms that matched this shloka.
  final List<String> matchedTerms;

  /// Standard Bhagavad Gita citation (e.g. `BG 2.47`).
  String get citation => 'BG $chapterNumber.${shloka.verseNumber ?? 0}';

  @override
  List<Object?> get props => [
        chapterNumber,
        chapterName,
        shloka,
        score,
        matchedTerms,
      ];
}
