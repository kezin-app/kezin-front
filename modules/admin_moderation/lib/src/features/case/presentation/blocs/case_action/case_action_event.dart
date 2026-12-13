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

/// A screen that applies an action on a user opened: may this role do it?
final class CaseActionUserStartedEvent extends CaseActionEvent {
  const CaseActionUserStartedEvent();
}

/// Apply the confirmed action on a user, registering its case first.
final class CaseActionUserSubmittedEvent extends CaseActionEvent {
  const CaseActionUserSubmittedEvent(this.params);

  final ApplyUserActionParams params;

  @override
  List<Object?> get props => [params];
}

/// Forget the last result: a dialog opens clean.
final class CaseActionResetEvent extends CaseActionEvent {
  const CaseActionResetEvent();
}
