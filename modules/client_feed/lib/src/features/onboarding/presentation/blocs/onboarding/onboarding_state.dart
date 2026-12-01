part of 'onboarding_bloc.dart';

@freezed
sealed class OnboardingState with _$OnboardingState {
  const factory OnboardingState({
    @Default(StateStatus.initial()) StateStatus status,

    /// The cities and interests; null until loaded.
    OnboardingData? data,

    /// The city on screen.
    String? cityId,

    /// The interests on screen.
    @Default(<String>[]) List<String> interestIds,

    /// Saving the choices.
    @Default(StateStatus.initial()) StateStatus finishStatus,
  }) = _OnboardingState;
}
