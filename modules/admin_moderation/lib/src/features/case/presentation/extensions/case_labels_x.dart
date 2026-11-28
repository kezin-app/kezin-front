import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';

extension CaseSourceLabelX on CaseSource {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    CaseSource.app => l10n.caseSourceApp,
    CaseSource.webForm => l10n.caseSourceWebForm,
    CaseSource.staffRegistered => l10n.caseSourceStaff,
    CaseSource.system => l10n.caseSourceSystem,
  };
}

extension CaseOutcomeLabelX on CaseOutcome {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    CaseOutcome.actionTaken => l10n.caseOutcomeActionTaken,
    CaseOutcome.noViolationFound => l10n.caseOutcomeNoViolation,
  };
}

extension CaseActionTypeLabelX on CaseActionType {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    CaseActionType.approveEvent => l10n.caseActionApproveEvent,
    CaseActionType.declineEvent => l10n.caseActionDeclineEvent,
    CaseActionType.hideContent => l10n.caseActionHideContent,
    CaseActionType.removeContent => l10n.caseActionRemoveContent,
    CaseActionType.hideProfilePhoto => l10n.caseActionHideProfilePhoto,
    CaseActionType.unpublishEvent => l10n.caseActionUnpublishEvent,
    CaseActionType.cancelEvent => l10n.caseActionCancelEvent,
    CaseActionType.warn => l10n.caseActionWarn,
    CaseActionType.restrict => l10n.caseActionRestrict,
    CaseActionType.suspend => l10n.caseActionSuspend,
    CaseActionType.ban => l10n.caseActionBan,
    CaseActionType.restore => l10n.caseActionRestore,
    CaseActionType.liftAutomatedDecision =>
      l10n.caseActionLiftAutomatedDecision,
  };
}

extension CaseActionStatusLabelX on CaseActionStatus {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    CaseActionStatus.scheduled => l10n.caseActionStatusScheduled,
    CaseActionStatus.active => l10n.caseActionStatusActive,
    CaseActionStatus.ended => l10n.caseActionStatusEnded,
    CaseActionStatus.reverted => l10n.caseActionStatusReverted,
  };
}
