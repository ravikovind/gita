import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:gita/core/utils/theme.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

part 'theme_event.dart';


class ThemeBloc extends HydratedBloc<ThemeEvent, (ThemeMode, TextSizeMode)> {
  ThemeBloc() : super((ThemeMode.system, TextSizeMode.normal)) {
    on<SetTheme>((event, emit) => emit((event.mode, state.$2)));
    on<SetFontSize>((event, emit) => emit((state.$1, event.mode)));
  }

  @override
  (ThemeMode, TextSizeMode) fromJson(Map<String, dynamic> json) => (
        ThemeMode.values[int.tryParse('${json['theme']}') ?? 1],
        TextSizeMode.values[int.tryParse('${json['font_size']}') ?? 1]
      );

  @override
  Map<String, dynamic> toJson((ThemeMode, TextSizeMode) state) => {
        'theme': state.$1.index,
        'font_size': state.$2.index,
      };
}
