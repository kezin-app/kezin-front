part of 'filter_options_bloc.dart';

@freezed
sealed class FilterOptionsEvent with _$FilterOptionsEvent {
  /// Load (or retry) the options, names in [languageCode] (`ru`, `kk` or
  /// `en`).
  const factory FilterOptionsEvent.started({required String languageCode}) =
      _Started;
}
