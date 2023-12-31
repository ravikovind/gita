import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:gita/data/models/shloka.dart';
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
    on<Shlokas>(_onShlokas);
    on<History>(_onHistory);
  }

  final Repository repository;

  FutureOr<void> _onChapters(Chapters event, Emitter<GitaState> emit) async {
    try {
      emit(state.copyWith(isLoading: true));
      final List<Chapter> chapters = await repository.chapters();
      emit(state.copyWith(isLoading: false, chapters: [...chapters]));
      for (var i = 0; i < chapters.length; i++) {
        add(Shlokas(chapter: i));
      }
    } on Exception catch (_) {
      emit(state.copyWith(isLoading: false));
    }
  }

  FutureOr<void> _onShlokas(Shlokas event, Emitter<GitaState> emit) async {
    try {
      final i = event.chapter;
      var chapters = state.chapters;
      final chapter = chapters[i];
      final sloks = <Shloka>[];
      final versesCount = chapter.versesCount ?? 0;
      for (var j = 1; j <= versesCount; j++) {
        final shloka = await repository.sholka(i + 1, j);
        sloks.add(shloka);
        chapters[i] = chapter.copyWith(sloks: [...sloks]);
        emit(state.copyWith(chapters: [...chapters]));
      }
    } on Exception catch (_) {
      emit(state.copyWith(isLoading: false));
    }
  }

  FutureOr<void> _onHistory(History event, Emitter<GitaState> emit) {
    emit(state.copyWith(
      lastReadChapterIndex: event.chapter,
      lastReadShlokaIndex: event.shloka,
    ));
  }

  @override
  GitaState fromJson(Map<String, dynamic> json) => GitaState.fromJson(json);

  @override
  Map<String, dynamic> toJson(GitaState state) => state.toJson();
}

// how to use isolate in flutter compute function

