import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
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
    on<ReelPositionSaved>(
      (event, emit) => emit(state.copyWith(
        lastReelChapter: event.chapter,
        lastReelVerse: event.verse,
      )),
    );
  }

  final Repository repository;

  FutureOr<void> _onChapters(Chapters event, Emitter<GitaState> emit) async {
    try {
      emit(state.copyWith(busy: true, clearError: true));
      final List<Chapter> chapters = await repository.chapters();
      emit(state.copyWith(busy: false, chapters: [...chapters]));
    } catch (e, st) {
      // Surface the real failure (bad asset JSON, schema drift) instead of
      // silently leaving the user on an empty chapter list with no signal.
      _reportNonFatal(e, st);
      emit(state.copyWith(busy: false, error: e.toString()));
    }
  }

  /// Reports a non-fatal error to Crashlytics. Best-effort: Firebase is
  /// optional (e.g. unconfigured on Linux) and must never crash the app.
  void _reportNonFatal(Object error, StackTrace stackTrace) {
    try {
      FirebaseCrashlytics.instance.recordError(
        error,
        stackTrace,
        fatal: false,
      );
    } catch (_) {}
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
    } catch (e, st) {
      _reportNonFatal(e, st);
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
    } catch (e, st) {
      _reportNonFatal(e, st);
      emit(state.copyWith(busy: false));
    }
  }

  @override
  GitaState fromJson(Map<String, dynamic> json) => GitaState.fromJson(json);

  @override
  Map<String, dynamic> toJson(GitaState state) => state.toJson();
}
