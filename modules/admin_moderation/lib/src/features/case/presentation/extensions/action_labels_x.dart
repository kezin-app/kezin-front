import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/moderation_rule.dart';

extension CaseActionChoiceLabelX on CaseActionType {
  /// What choosing the type does ("Hide content"), for the action dialog;
  /// the past-tense `label` names an action already taken.
  String choiceLabel(AdminModerationLocalizations l10n) => switch (this) {
    CaseActionType.approveEvent => l10n.caseActionChoiceApproveEvent,
    CaseActionType.declineEvent => l10n.caseActionChoiceDeclineEvent,
    CaseActionType.hideContent => l10n.caseActionChoiceHideContent,
    CaseActionType.removeContent => l10n.caseActionChoiceRemoveContent,
    CaseActionType.hideProfilePhoto => l10n.caseActionChoiceHideProfilePhoto,
    CaseActionType.unpublishEvent => l10n.caseActionChoiceUnpublishEvent,
    CaseActionType.cancelEvent => l10n.caseActionChoiceCancelEvent,
    CaseActionType.warn => l10n.caseActionChoiceWarn,
    CaseActionType.restrict => l10n.caseActionChoiceRestrict,
    CaseActionType.suspend => l10n.caseActionChoiceSuspend,
    CaseActionType.ban => l10n.caseActionChoiceBan,
    CaseActionType.restore => l10n.caseActionChoiceRestore,
    CaseActionType.liftAutomatedDecision =>
      l10n.caseActionChoiceLiftAutomatedDecision,
  };
}

extension CaseRestrictionKindLabelX on CaseRestrictionKind {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    CaseRestrictionKind.noPublicEventCreation =>
      l10n.caseActionRestrictionNoPublicEvents,
    CaseRestrictionKind.approvalOnlyJoining =>
      l10n.caseActionRestrictionApprovalOnly,
    CaseRestrictionKind.invitationCooldown =>
      l10n.caseActionRestrictionInvitationCooldown,
  };
}

extension ModerationRuleLabelX on ModerationRule {
  /// The title from the module's ARB (there is no server list, Q5).
  String title(AdminModerationLocalizations l10n) => switch (code) {
    'P1' => l10n.moderationRuleP1,
    'P2' => l10n.moderationRuleP2,
    'P3' => l10n.moderationRuleP3,
    'P4' => l10n.moderationRuleP4,
    'P5' => l10n.moderationRuleP5,
    'P6' => l10n.moderationRuleP6,
    'P7' => l10n.moderationRuleP7,
    'P8' => l10n.moderationRuleP8,
    'P9' => l10n.moderationRuleP9,
    'P10' => l10n.moderationRuleP10,
    'P11' => l10n.moderationRuleP11,
    'P12' => l10n.moderationRuleP12,
    'P13' => l10n.moderationRuleP13,
    'P14' => l10n.moderationRuleP14,
    'P15' => l10n.moderationRuleP15,
    'P16' => l10n.moderationRuleP16,
    'P17' => l10n.moderationRuleP17,
    'P18' => l10n.moderationRuleP18,
    'P19' => l10n.moderationRuleP19,
    'R1' => l10n.moderationRuleR1,
    'R2' => l10n.moderationRuleR2,
    'R3' => l10n.moderationRuleR3,
    'R4' => l10n.moderationRuleR4,
    'R5' => l10n.moderationRuleR5,
    'R6' => l10n.moderationRuleR6,
    'R7' => l10n.moderationRuleR7,
    'R8' => l10n.moderationRuleR8,
    'R9' => l10n.moderationRuleR9,
    'R10' => l10n.moderationRuleR10,
    'R11' => l10n.moderationRuleR11,
    'R12' => l10n.moderationRuleR12,
    'R13' => l10n.moderationRuleR13,
    'R14' => l10n.moderationRuleR14,
    'R15' => l10n.moderationRuleR15,
    'R16' => l10n.moderationRuleR16,
    'R17' => l10n.moderationRuleR17,
    _ => code,
  };

  /// "P6 · Fraud and deception", the picker row.
  String optionLabel(AdminModerationLocalizations l10n) =>
      '$code · ${title(l10n)}';
}
