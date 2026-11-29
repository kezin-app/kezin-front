import 'package:admin_moderation/src/features/case/domain/entities/action_rules.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';
import 'package:admin_moderation/src/features/case/domain/entities/moderation_rule.dart';

/// What is wrong with the decision form of an invitation file.
enum InvitationFileFieldError {
  decisionMissing,
  ruleMissing,
  reasonMissing,
  daysInvalid,
  templateMissing,
}

/// The rules of the decision on an invitation file (BRQ-13 S9 step 3, R15;
/// BRQ-11 A8): a warning and a cooldown need a rule and a reason, a cooldown
/// 7 to 30 days (unless it confirms the automatic cooldown), and every
/// decision a reply template. The server stays the authority.
abstract final class InvitationFileRules {
  static const minDays = 7;
  static const maxDays = 30;
  static const reasonMaxLength = ActionRules.reasonMaxLength;

  /// The outcome every reporter's reply states: "Action taken" for a
  /// measure, "No violation found" otherwise (BRQ-13 S9 step 4).
  static CaseOutcome outcomeOf(InvitationFileDecision decision) =>
      decision == InvitationFileDecision.noViolation
      ? CaseOutcome.noViolationFound
      : CaseOutcome.actionTaken;

  /// The errors of the form fields; empty when it can be sent.
  /// [confirmsAutomated]: the automatic cooldown is already active, so a
  /// cooldown needs no days (BRQ-13 A25).
  static Set<InvitationFileFieldError> validate({
    required InvitationFileDecision? decision,
    required String? ruleCode,
    required String? reason,
    required int? days,
    required String? templateId,
    bool confirmsAutomated = false,
  }) {
    final measure =
        decision == InvitationFileDecision.warning ||
        decision == InvitationFileDecision.invitationCooldown;
    return {
      if (decision == null) InvitationFileFieldError.decisionMissing,
      if (measure && ModerationRule.byCode(ruleCode) == null)
        InvitationFileFieldError.ruleMissing,
      if (measure && (reason ?? '').trim().isEmpty)
        InvitationFileFieldError.reasonMissing,
      if (decision == InvitationFileDecision.invitationCooldown &&
          !confirmsAutomated &&
          (days == null || days < minDays || days > maxDays))
        InvitationFileFieldError.daysInvalid,
      if (templateId == null) InvitationFileFieldError.templateMissing,
    };
  }
}
