part of 'localization_bloc.dart';

class LocalizationState extends Equatable {
  const LocalizationState({
    this.locale = const Locale('en', 'GB'),
  });
  final Locale locale;

  /// copyWith method is used to create a new instance of LocalizationState
  /// with the updated values.
  LocalizationState copyWith({
    Locale? locale,
  }) {
    return LocalizationState(
      locale: locale ?? this.locale,
    );
  }

  /// fromJson method is used to convert the json data to LocalizationState.
  /// This method is used by HydratedBloc.
  factory LocalizationState.fromJson(Map<String, dynamic> json) {
    return LocalizationState(
      locale: Locale(
        json['languageCode']?.toString() ?? 'en',
        json['countryCode']?.toString(),
      ),
    );
  }

  /// toJson method is used to convert the LocalizationState to json data.
  /// This method is used by HydratedBloc.
  Map<String, dynamic> toJson() {
    return {
      'languageCode': locale.languageCode,
      'countryCode': locale.countryCode,
    };
  }

  @override
  List<Object> get props => [locale];
}
