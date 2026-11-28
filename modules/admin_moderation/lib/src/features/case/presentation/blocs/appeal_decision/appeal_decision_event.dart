part of 'appeal_decision_bloc.dart';

sealed class AppealDecisionEvent extends Equatable {
  const AppealDecisionEvent();

  @override
  List<Object?> get props => const [];
}

/// Decide the appeal in [params].
final class AppealDecisionSubmittedEvent extends AppealDecisionEvent {
  const AppealDecisionSubmittedEvent(this.params);

  final DecideAppealParams params;

  @override
  List<Object?> get props => [params];
}

/// Forget the last result, when the decision dialog opens again.
final class AppealDecisionResetEvent extends AppealDecisionEvent {
  const AppealDecisionResetEvent();
}
