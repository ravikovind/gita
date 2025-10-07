import 'package:equatable/equatable.dart';
import 'package:flutter/painting.dart' show Locale;
import 'package:hydrated_bloc/hydrated_bloc.dart';

part 'localization_event.dart';
part 'localization_state.dart';

class LocalizationBloc
    extends HydratedBloc<LocalizationEvent, LocalizationState> {
  LocalizationBloc() : super(const LocalizationState()) {
    on<ChangeLanguage>(_onChangeLanguage);
  }

  void _onChangeLanguage(
    ChangeLanguage event,
    Emitter<LocalizationState> emit,
  ) {
    emit(
      LocalizationState(
        locale: event.locale,
      ),
    );
  }

  @override
  LocalizationState fromJson(Map<String, dynamic> json) =>
      LocalizationState.fromJson(json);

  @override
  Map<String, dynamic> toJson(LocalizationState state) => state.toJson();
}
