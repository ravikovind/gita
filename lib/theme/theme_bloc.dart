import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

part 'theme_event.dart';

class ThemeBloc extends HydratedBloc<ThemeEvent, ThemeMode> {
  ThemeBloc() : super(ThemeMode.system) {
    on<ToggleTheme>((event, emit) {
      return emit(state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
    });
    on<SetTheme>((event, emit) {
      return emit(event.themeMode);
    });
  }

  @override
  ThemeMode fromJson(Map<String, dynamic> json) =>
      ThemeMode.values[int.tryParse('${json['theme']}') ?? 1];

  @override
  Map<String, dynamic> toJson(ThemeMode state) => {'theme': state.index};
}
