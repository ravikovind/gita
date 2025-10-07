part of 'theme_bloc.dart';

abstract class ThemeEvent extends Equatable {
  const ThemeEvent();
  @override
  List<Object> get props => [];
}

final class SetTheme extends ThemeEvent {
  final ThemeMode mode;
  const SetTheme({required this.mode});
  @override
  List<Object> get props => [mode];
}

final class SetFontSize extends ThemeEvent {
  final TextSizeMode mode;
  const SetFontSize({required this.mode});
  @override
  List<Object> get props => [mode];
}
