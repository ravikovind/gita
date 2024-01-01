part of 'gita_bloc.dart';

class GitaState extends Equatable {
  const GitaState({
    this.isLoading = false,
    this.chapters = const <Chapter>[],
    this.completed = const <int, List<int>>{},
  });
  final bool isLoading;
  final List<Chapter> chapters;
  final Map<int, List<int>> completed;

  /// copyWith method is used to create a new instance of GitaState
  /// with the updated values.
  GitaState copyWith({
    bool? isLoading,
    List<Chapter>? chapters,
    Map<int, List<int>>? completed,
  }) {
    return GitaState(
      isLoading: isLoading ?? this.isLoading,
      chapters: chapters ?? this.chapters,
      completed: completed ?? this.completed,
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
      completed: (json['completed'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(
              int.parse(k),
              (e as List<dynamic>).map((e) => e as int).toList(),
            ),
          ) ??
          <int, List<int>>{},
    );
  }

  /// toJson method is used to convert the GitaState to json data.
  /// This method is used by HydratedBloc.
  Map<String, dynamic> toJson() {
    return {
      'chaptersOf': chapters.map((e) => e.toJson()).toList(),
      'completed': completed.map(
        (k, e) => MapEntry(
          k.toString(),
          e,
        ),
      ),
    };
  }

  @override
  List<Object> get props => [
        isLoading,
        chapters,
        completed,
      ];
}
