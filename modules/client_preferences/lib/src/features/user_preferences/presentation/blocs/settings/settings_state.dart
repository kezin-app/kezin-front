part of 'settings_bloc.dart';

@freezed
sealed class SettingsState with _$SettingsState {
  const factory SettingsState({
    @Default(StateStatus.initial()) StateStatus loadStatus,

    /// The values shown; null until loaded.
    SettingsData? data,

    /// The change being saved (the control is inert meanwhile).
    @Default(<SettingsChange>{}) Set<SettingsChange> saving,

    /// The last failed save; [failureSerial] tells a new one from the same.
    Failure? saveFailure,
    @Default(0) int failureSerial,
  }) = _SettingsState;
}

/// What is being saved.
enum SettingsChange { feed, location, marketing }
