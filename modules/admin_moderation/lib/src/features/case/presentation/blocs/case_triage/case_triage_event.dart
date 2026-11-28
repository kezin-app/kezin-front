part of 'case_triage_bloc.dart';

sealed class CaseTriageEvent extends Equatable {
  const CaseTriageEvent();

  @override
  List<Object?> get props => const [];
}

/// Set [severity] with an optional [note] on [caseId].
final class CaseTriageSubmittedEvent extends CaseTriageEvent {
  const CaseTriageSubmittedEvent({
    required this.caseId,
    required this.severity,
    this.note,
  });

  final String caseId;
  final ReportSeverity severity;
  final String? note;

  @override
  List<Object?> get props => [caseId, severity, note];
}
