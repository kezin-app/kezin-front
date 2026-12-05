part of 'moderation_decision_bloc.dart';

@freezed
sealed class ModerationDecisionState with _$ModerationDecisionState {
  const factory ModerationDecisionState({
    @Default(StateStatus.initial()) StateStatus status,

    /// Retry after a failed load is running: the error stays on screen
    /// with its Retry button loading.
    @Default(false) bool retrying,
    ModerationDecision? decision,
  }) = _ModerationDecisionState;
}
