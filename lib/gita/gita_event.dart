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

/// Remembers the last verse seen in Verse Reels, so reopening the feed
/// resumes there instead of restarting from chapter 1.
class ReelPositionSaved extends GitaEvent {
  const ReelPositionSaved(this.chapter, this.verse);
  final int chapter;
  final int verse;
  @override
  List<Object> get props => [chapter, verse];
}
