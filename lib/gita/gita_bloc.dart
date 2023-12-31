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
  }

  final Repository repository;

  FutureOr<void> _onChapters(Chapters event, Emitter<GitaState> emit) async {
    try {
      emit(state.copyWith(isLoading: true));
      final List<Chapter> chapters = await repository.chapters();
      emit(state.copyWith(isLoading: false, chapters: [...chapters]));
    } on Exception catch (_) {
      emit(state.copyWith(isLoading: false));
    }
  }

  @override
  GitaState fromJson(Map<String, dynamic> json) => GitaState.fromJson(json);

  @override
  Map<String, dynamic> toJson(GitaState state) => state.toJson();
}

// how to use isolate in flutter compute function

