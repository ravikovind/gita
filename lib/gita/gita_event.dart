part of 'gita_bloc.dart';

abstract class GitaEvent extends Equatable {
  const GitaEvent();
  @override
  List<Object> get props => [];
}

class Chapters extends GitaEvent {}

class Shlokas extends GitaEvent {
  const Shlokas({
    required this.chapter,
  });
  final int chapter;
  @override
  List<Object> get props => [chapter];
}

class History extends GitaEvent {
  const History({
    required this.chapter,
    required this.shloka,
  });
  final int chapter;
  final int shloka;
  @override
  List<Object> get props => [chapter, shloka];
}
