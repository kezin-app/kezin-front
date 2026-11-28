import 'package:admin_moderation/src/features/case/domain/entities/appeal_subject.dart';
import 'package:equatable/equatable.dart';

/// The decision on an appeal (`AdminReportAppealDecisionRequest`): the
/// outcome, the rule and facts the revert or the lift cites, and the reply
/// from an `appeal_reply` template as the moderator completed it.
final class AppealDecisionRequest extends Equatable {
  const AppealDecisionRequest({
    required this.caseId,
    required this.outcome,
    required this.ruleCode,
    required this.reason,
    required this.templateId,
    required this.text,
  });

  final String caseId;

  /// Only [AppealOutcome.upheld] or [AppealOutcome.rejected].
  final AppealOutcome outcome;

  /// "P1" to "P19" or "R1" to "R17".
  final String ruleCode;
  final String reason;
  final String templateId;
  final String text;

  @override
  List<Object?> get props => [
    caseId,
    outcome,
    ruleCode,
    reason,
    templateId,
    text,
  ];
}
