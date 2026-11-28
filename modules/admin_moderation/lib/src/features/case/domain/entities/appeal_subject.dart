import 'package:admin_moderation/src/common/domain/entities/report_staff_ref.dart';
import 'package:equatable/equatable.dart';

/// What an appeal contests (`AdminReportAppealSubject.subject_type`).
enum AppealSubjectType { caseReply, moderationDecision, automatedDecision }

/// How an appeal ended (`AdminReportAppealOutcome`): upheld reverts the
/// subject, rejected keeps it.
enum AppealOutcome { upheld, rejected, resolved }

/// The decision or reply an appeal contests (`AdminReportAppealSubject`):
/// the case of the reply or decision, the moderation action, the automated
/// decision and who decided (null for an automated decision, BRQ-13 A4).
final class AppealSubject extends Equatable {
  const AppealSubject({
    required this.type,
    this.caseId,
    this.moderationActionId,
    this.automatedDecisionId,
    this.decidedBy,
  });

  final AppealSubjectType type;
  final String? caseId;
  final String? moderationActionId;
  final String? automatedDecisionId;
  final ReportStaffRef? decidedBy;

  @override
  List<Object?> get props => [
    type,
    caseId,
    moderationActionId,
    automatedDecisionId,
    decidedBy,
  ];
}
