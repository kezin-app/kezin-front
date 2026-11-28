part of 'case_assignment_bloc.dart';

sealed class CaseAssignmentEvent extends Equatable {
  const CaseAssignmentEvent();

  @override
  List<Object?> get props => const [];
}

/// Assign [caseId] to [assignee], or unassign it.
final class CaseAssignmentRequestedEvent extends CaseAssignmentEvent {
  const CaseAssignmentRequestedEvent({
    required this.caseId,
    required this.assignee,
  });

  final String caseId;
  final CaseAssignee assignee;

  @override
  List<Object?> get props => [caseId, assignee];
}
