part of 'gita_bloc.dart';

abstract class GitaEvent extends Equatable {
  const GitaEvent();
  @override
  List<Object> get props => [];
}

class Chapters extends GitaEvent {}

class MarkedAsRead extends GitaEvent {
  const MarkedAsRead(this.chapter);
  final Chapter chapter;
  @override
  List<Object> get props => [chapter];
}

class MarkedAsUnRead extends GitaEvent {
  const MarkedAsUnRead(this.chapter);
  final Chapter chapter;
  @override
  List<Object> get props => [chapter];
}
