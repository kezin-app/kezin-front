part of 'moderation_decision_bloc.dart';

@freezed
sealed class ModerationDecisionState with _$ModerationDecisionState {
  const factory ModerationDecisionState({
    @Default(StateStatus.initial()) StateStatus status,
    ModerationDecision? decision,
  }) = _ModerationDecisionState;
}
