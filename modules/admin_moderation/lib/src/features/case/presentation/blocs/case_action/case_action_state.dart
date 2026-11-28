part of 'case_action_bloc.dart';

final class CaseActionState extends Equatable {
  const CaseActionState({
    this.status = const StateStatus.initial(),
    this.applied,
  });

  final StateStatus status;

  /// What the last successful action left behind.
  final AppliedAction? applied;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, applied];
}
