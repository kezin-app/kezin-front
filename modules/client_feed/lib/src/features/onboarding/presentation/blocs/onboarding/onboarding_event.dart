part of 'onboarding_bloc.dart';

@freezed
sealed class OnboardingEvent with _$OnboardingEvent {
  /// The screen opened or Retry was tapped; names in [languageCode].
  const factory OnboardingEvent.started({required String languageCode}) =
      _Started;

  const factory OnboardingEvent.cityChanged(String cityId) = _CityChanged;

  const factory OnboardingEvent.interestToggled({
    required String id,
    required bool selected,
  }) = _InterestToggled;

  /// "Continue" with the choices on screen.
  const factory OnboardingEvent.continued() = _Continued;

  /// "Skip".
  const factory OnboardingEvent.skipped() = _Skipped;
}
