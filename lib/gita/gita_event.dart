part of 'gita_bloc.dart';

abstract class GitaEvent extends Equatable {
  const GitaEvent();
  @override
  List<Object> get props => [];
}

class Chapters extends GitaEvent {}
