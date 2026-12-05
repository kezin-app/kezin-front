part of 'automated_decision_bloc.dart';

@freezed
sealed class AutomatedDecisionEvent with _$AutomatedDecisionEvent {
  const factory AutomatedDecisionEvent.started() = AutomatedDecisionStarted;
}
