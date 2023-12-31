part of 'gita_bloc.dart';

class GitaState extends Equatable {
  const GitaState({
    this.isLoading = false,
    this.chapters = const <Chapter>[],
  });
  final bool isLoading;
  final List<Chapter> chapters;

  /// copyWith method is used to create a new instance of GitaState
  /// with the updated values.
  GitaState copyWith({
    bool? isLoading,
    List<Chapter>? chapters,
    int? lastReadChapterIndex,
    int? lastReadShlokaIndex,
  }) {
    return GitaState(
      isLoading: isLoading ?? this.isLoading,
      chapters: chapters ?? this.chapters,
    );
  }

  /// fromJson method is used to convert the json data to GitaState.
  /// This method is used by HydratedBloc.

  factory GitaState.fromJson(Map<String, dynamic> json) {
    return GitaState(
      chapters: (json['chaptersOf'] as List<dynamic>?)
              ?.map((e) => Chapter.fromJson(e as Map<String, dynamic>))
              .toList() ??
          <Chapter>[],
    );
  }

  /// toJson method is used to convert the GitaState to json data.
  /// This method is used by HydratedBloc.
  Map<String, dynamic> toJson() {
    return {
      'chaptersOf': chapters.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object> get props => [
        isLoading,
        chapters,
      ];
}
