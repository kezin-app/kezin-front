part of 'moderation_decision_bloc.dart';

@freezed
sealed class ModerationDecisionEvent with _$ModerationDecisionEvent {
  const factory ModerationDecisionEvent.started() = ModerationDecisionStarted;
}
