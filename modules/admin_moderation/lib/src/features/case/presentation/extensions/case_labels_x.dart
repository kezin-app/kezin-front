import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/features/case/domain/entities/age_check_resolution.dart';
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

extension ReportSeverityTriageLabelX on ReportSeverity {
  /// "S1" to "S4".
  String get code => name.toUpperCase();

  /// What the severity means (BRQ-13 R5).
  String meaning(AdminModerationLocalizations l10n) => switch (this) {
    ReportSeverity.s1 => l10n.caseTriageS1,
    ReportSeverity.s2 => l10n.caseTriageS2,
    ReportSeverity.s3 => l10n.caseTriageS3,
    ReportSeverity.s4 => l10n.caseTriageS4,
  };
}

extension AgeCheckOutcomeLabelX on AgeCheckOutcome {
  /// The name of an outcome in the confirmation snackbar.
  String label(AdminModerationLocalizations l10n) => switch (this) {
    AgeCheckOutcome.refuted => l10n.caseAgeCheckRefuted,
    AgeCheckOutcome.confirmedMinor => l10n.caseAgeCheckConfirmedMinor,
    AgeCheckOutcome.expired => l10n.caseAgeCheckExpiredLabel,
  };
}

extension AgeCheckResolutionLabelX on AgeCheckResolution {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    AgeCheckResolution.refuted => l10n.caseAgeCheckRefuted,
    AgeCheckResolution.confirmedMinor => l10n.caseAgeCheckConfirmedMinor,
  };
}
