part of 'gita_bloc.dart';

class GitaState extends Equatable {
  const GitaState({
    this.busy = false,
    this.chapters = const <Chapter>[],
    this.completed = const <int, List<int>>{},
    this.error,
    this.lastReelChapter,
    this.lastReelVerse,
  });
  final bool busy;
  final List<Chapter> chapters;
  final Map<int, List<int>> completed;

  /// Set when [Service.chapters] fails to load/merge the bundled
  /// `gita/*.json` assets (bad JSON, schema drift). `null` when the last
  /// load succeeded.
  final String? error;

  /// Last verse shown in Verse Reels, so reopening it resumes there.
  final int? lastReelChapter;
  final int? lastReelVerse;

  /// copyWith method is used to create a new instance of GitaState
  /// with the updated values.
  GitaState copyWith({
    bool? busy,
    List<Chapter>? chapters,
    Map<int, List<int>>? completed,
    String? error,
    bool clearError = false,
    int? lastReelChapter,
    int? lastReelVerse,
  }) {
    return GitaState(
      busy: busy ?? this.busy,
      chapters: chapters ?? this.chapters,
      completed: completed ?? this.completed,
      error: clearError ? null : (error ?? this.error),
      lastReelChapter: lastReelChapter ?? this.lastReelChapter,
      lastReelVerse: lastReelVerse ?? this.lastReelVerse,
    );
  }

  /// fromJson method is used to convert the json data to GitaState.
  /// This method is used by HydratedBloc.

  factory GitaState.fromJson(Map<String, dynamic> json) {
    return GitaState(
      completed: (json['completed'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(
              int.parse(k),
              (e as List<dynamic>).map((e) => e as int).toList(),
            ),
          ) ??
          <int, List<int>>{},
      lastReelChapter: json['lastReelChapter'] as int?,
      lastReelVerse: json['lastReelVerse'] as int?,
    );
  }

  /// toJson method is used to convert the GitaState to json data.
  /// This method is used by HydratedBloc.
  ///
  /// Only [completed] verse progress is persisted; [chapters] are loaded
  /// from bundled assets in a background isolate via [Service.chapters].
  Map<String, dynamic> toJson() {
    return {
      'completed': completed.map(
        (k, e) => MapEntry(
          k.toString(),
          e,
        ),
      ),
      if (lastReelChapter != null) 'lastReelChapter': lastReelChapter,
      if (lastReelVerse != null) 'lastReelVerse': lastReelVerse,
    };
  }

  @override
  List<Object?> get props => [
        busy,
        chapters,
        completed,
        error,
        lastReelChapter,
        lastReelVerse,
      ];
}
