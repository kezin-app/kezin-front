part of 'automated_decision_bloc.dart';

@freezed
sealed class AutomatedDecisionState with _$AutomatedDecisionState {
  const factory AutomatedDecisionState({
    @Default(StateStatus.initial()) StateStatus status,

    /// Retry after a failed load is running: the error stays on screen
    /// with its Retry button loading.
    @Default(false) bool retrying,
    AutomatedDecision? decision,
  }) = _AutomatedDecisionState;
}
