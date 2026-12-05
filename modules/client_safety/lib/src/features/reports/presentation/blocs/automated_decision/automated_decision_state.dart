part of 'automated_decision_bloc.dart';

@freezed
sealed class AutomatedDecisionState with _$AutomatedDecisionState {
  const factory AutomatedDecisionState({
    @Default(StateStatus.initial()) StateStatus status,
    AutomatedDecision? decision,
  }) = _AutomatedDecisionState;
}
