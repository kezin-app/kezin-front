import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_moderation/src/features/case/data/mappers/case_mapper.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/appeal_decision_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/appeal_subject.dart';
import 'package:admin_moderation/src/features/case/domain/entities/automated_decision.dart';

extension AppealSubjectMapper on api.AdminReportAppealSubject {
  AppealSubject toEntity() => AppealSubject(
    type: switch (subjectType) {
      api.AdminReportAppealSubjectSubjectType.caseReply =>
        AppealSubjectType.caseReply,
      api.AdminReportAppealSubjectSubjectType.moderationDecision =>
        AppealSubjectType.moderationDecision,
      api.AdminReportAppealSubjectSubjectType.automatedDecision =>
        AppealSubjectType.automatedDecision,
    },
    caseId: caseId,
    moderationActionId: moderationActionId,
    automatedDecisionId: automatedDecisionId,
    decidedBy: decidedBy?.toEntity(),
  );
}

extension AppealOutcomeMapper on api.AdminReportAppealOutcome {
  AppealOutcome toEntity() => switch (this) {
    api.AdminReportAppealOutcome.upheld => AppealOutcome.upheld,
    api.AdminReportAppealOutcome.rejected => AppealOutcome.rejected,
    api.AdminReportAppealOutcome.resolved => AppealOutcome.resolved,
  };
}

extension AppealDecisionRequestMapper on AppealDecisionRequest {
  api.AdminReportAppealDecisionRequest toApi() =>
      api.AdminReportAppealDecisionRequest(
        appealOutcome: outcome == AppealOutcome.upheld
            ? api.AdminReportAppealDecisionRequestAppealOutcome.upheld
            : api.AdminReportAppealDecisionRequestAppealOutcome.rejected,
        ruleCode: api.AdminReportRuleCode(ruleCode),
        reason: reason,
        templateId: templateId,
        replyText: text,
      );
}

extension AutomatedDecisionMapper on api.AdminReportAutomatedDecision {
  AutomatedDecision toEntity() => AutomatedDecision(
    id: automatedDecisionId,
    userId: userId,
    type: switch (decisionType) {
      api.AdminReportAutomatedDecisionDecisionType.approvalOnlyJoining =>
        AutomatedDecisionType.approvalOnlyJoining,
      api.AdminReportAutomatedDecisionDecisionType.invitationCooldown =>
        AutomatedDecisionType.invitationCooldown,
      api.AdminReportAutomatedDecisionDecisionType.eventAutoHide =>
        AutomatedDecisionType.eventAutoHide,
    },
    subjectId: subjectId,
    metricName: metricName,
    metricValue: metricValue,
    threshold: threshold,
    unit: switch (unit) {
      api.AdminReportAutomatedDecisionUnit.percent =>
        AutomatedDecisionUnit.percent,
      api.AdminReportAutomatedDecisionUnit.count => AutomatedDecisionUnit.count,
    },
    isLifted: status == api.AdminReportAutomatedDecisionStatus.lifted,
    appliedAt: appliedAt,
    endsAt: endsAt,
    liftedAt: liftedAt,
    liftReason: switch (liftReason) {
      api.LiftReason.appealUpheld => ActionLiftReason.appealUpheld,
      api.LiftReason.moderatorLifted => ActionLiftReason.moderatorLifted,
      _ => null,
    },
  );
}
