part of 'gita_bloc.dart';

abstract class GitaEvent extends Equatable {
  const GitaEvent();
  @override
  List<Object> get props => [];
}

class Chapters extends GitaEvent {}

class Read extends GitaEvent {
  const Read(this.chapter);
  final Chapter chapter;
  @override
  List<Object> get props => [chapter];
}

class UnRead extends GitaEvent {
  const UnRead(this.chapter);
  final Chapter chapter;
  @override
  List<Object> get props => [chapter];
}
