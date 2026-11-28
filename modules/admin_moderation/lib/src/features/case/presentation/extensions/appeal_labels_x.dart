import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/features/case/domain/entities/appeal_subject.dart';
import 'package:admin_moderation/src/features/case/domain/entities/automated_decision.dart';

extension AppealSubjectTypeLabelX on AppealSubjectType {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    AppealSubjectType.caseReply => l10n.caseAppealSubjectCaseReply,
    AppealSubjectType.moderationDecision =>
      l10n.caseAppealSubjectModerationDecision,
    AppealSubjectType.automatedDecision =>
      l10n.caseAppealSubjectAutomatedDecision,
  };
}

extension AppealOutcomeLabelX on AppealOutcome {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    AppealOutcome.upheld => l10n.caseAppealOutcomeUpheld,
    AppealOutcome.rejected => l10n.caseAppealOutcomeRejected,
    AppealOutcome.resolved => l10n.caseAppealOutcomeResolved,
  };
}

extension AutomatedDecisionTypeLabelX on AutomatedDecisionType {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    AutomatedDecisionType.approvalOnlyJoining =>
      l10n.caseAutomatedTypeApprovalOnlyJoining,
    AutomatedDecisionType.invitationCooldown =>
      l10n.caseAutomatedTypeInvitationCooldown,
    AutomatedDecisionType.eventAutoHide => l10n.caseAutomatedTypeEventAutoHide,
  };
}
