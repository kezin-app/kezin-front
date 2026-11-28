part of 'case_assignment_bloc.dart';

final class CaseAssignmentState extends Equatable {
  const CaseAssignmentState({
    this.status = const StateStatus.initial(),
    this.assigned,
  });

  final StateStatus status;

  /// The case as the server returned it after the last assignment.
  final CaseDetail? assigned;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, assigned];
}
