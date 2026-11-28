part of 'case_action_bloc.dart';

sealed class CaseActionEvent extends Equatable {
  const CaseActionEvent();

  @override
  List<Object?> get props => const [];
}

/// Apply the action (and its follow-up) in [params].
final class CaseActionSubmittedEvent extends CaseActionEvent {
  const CaseActionSubmittedEvent(this.params);

  final ApplyActionParams params;

  @override
  List<Object?> get props => [params];
}

/// Forget the last result: a dialog opens clean.
final class CaseActionResetEvent extends CaseActionEvent {
  const CaseActionResetEvent();
}
