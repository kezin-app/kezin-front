part of 'case_action_bloc.dart';

final class CaseActionState extends Equatable {
  const CaseActionState({
    this.status = const StateStatus.initial(),
    this.applied,
    this.registeredCaseId,
    this.canApply,
  });

  final StateStatus status;

  /// What the last successful action left behind.
  final AppliedAction? applied;

  /// The case registered for an action on a user, also when the action
  /// itself then failed.
  final String? registeredCaseId;

  /// Whether the role may apply actions on a user; null until known.
  final bool? canApply;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, applied, registeredCaseId, canApply];
}
