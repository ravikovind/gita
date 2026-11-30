import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import 'package:gita/data/models/chapter.dart';
import 'package:gita/data/repositories/repository.dart';

part 'gita_event.dart';
part 'gita_state.dart';

class GitaBloc extends HydratedBloc<GitaEvent, GitaState> {
  GitaBloc({
    required this.repository,
  }) : super(const GitaState()) {
    on<Chapters>(_onChapters);
    on<MarkedAsRead>(_onRead);
    on<MarkedAsUnRead>(_onUnRead);
  }

  final Repository repository;

  FutureOr<void> _onChapters(Chapters event, Emitter<GitaState> emit) async {
    try {
      emit(state.copyWith(busy: true));
      final List<Chapter> chapters = await repository.chapters();
      emit(state.copyWith(busy: false, chapters: [...chapters]));
    } on Exception catch (_) {
      emit(state.copyWith(busy: false));
    }
  }

  FutureOr<void> _onRead(MarkedAsRead event, Emitter<GitaState> emit) async {
    try {
      final completed = {...state.completed};
      final number = event.chapter.chapterNumber ?? 0;
      if (number == 0) return;
      final verses = event.chapter.shlokas
          .map((e) => e.verseNumber ?? 0)
          .toList()
        ..removeWhere((element) => element == 0);
      final completedVerses = <int>{...verses}.toList();
      completed[number] = completedVerses;
      emit(state.copyWith(completed: completed));
    } on Exception catch (_) {
      emit(state.copyWith(busy: false));
    }
  }

  FutureOr<void> _onUnRead(MarkedAsUnRead event, Emitter<GitaState> emit) async {
    try {
      final completed = {...state.completed};
      final number = event.chapter.chapterNumber ?? 0;
      final verses = event.chapter.shlokas
          .map((e) => e.verseNumber ?? 0)
          .toList()
        ..removeWhere((element) => element == 0);
      if (number == 0) return;

      if (verses.isEmpty) {
        completed.remove(number);
      } else {
        completed[number] = verses;
      }
      emit(state.copyWith(completed: completed));
    } on Exception catch (_) {
      emit(state.copyWith(busy: false));
    }
  }

  @override
  GitaState fromJson(Map<String, dynamic> json) => GitaState.fromJson(json);

  @override
  Map<String, dynamic> toJson(GitaState state) => state.toJson();
}
