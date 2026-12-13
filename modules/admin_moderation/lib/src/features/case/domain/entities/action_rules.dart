import 'package:admin_moderation/src/features/case/domain/entities/action_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/moderation_rule.dart';

/// A field the dialog can refuse (BRQ-13 S2 step 2, AC6).
enum ActionFieldError {
  ruleMissing,
  reasonMissing,
  restrictionKindMissing,
  durationInvalid,
  reviewRoundMissing,
}

/// An inclusive number of days.
final class ActionDurationRange {
  const ActionDurationRange(this.min, this.max);

  final int min;
  final int max;

  bool contains(int days) => days >= min && days <= max;
}

/// The rules of an action that do not need the server: which types need a
/// rule and a reason, which need a duration or a restriction kind. The
/// server stays the authority and answers `ADMIN_REPORT_RULE_REQUIRED`,
/// `ADMIN_REPORT_DURATION_INVALID` for what slips through.
abstract final class ActionRules {
  /// Longest reason and evidence text the dialog accepts.
  static const reasonMaxLength = 1000;
  static const evidenceMaxLength = 500;

  /// Restrict: 7 to 30 days (S2 step 1).
  static const restrictDuration = ActionDurationRange(7, 30);

  /// Suspend: 7 to 90 days (S2 step 1).
  static const suspendDuration = ActionDurationRange(7, 90);

  /// The suspension that follows a confirmed P19 event: 7 to 30 days (AC5).
  static const p19SuspendDuration = ActionDurationRange(7, 30);

  /// The rule that triggers the removal-and-suspend flow.
  static const p19 = 'P19';

  /// Every type except `approve_event` and `restore` needs a rule and a
  /// reason (D-34): they restrict nobody.
  static bool needsRuleAndReason(CaseActionType type) =>
      type != CaseActionType.approveEvent && type != CaseActionType.restore;

  /// An approval or a decline of an event under review: it carries the
  /// review round of the case (BRQ-04 S4).
  static bool isEventDecision(CaseActionType type) =>
      type == CaseActionType.approveEvent ||
      type == CaseActionType.declineEvent;

  /// The days a [type] takes, or null when it takes none. A suspension of a
  /// [suspectedMinor] has no duration: it lasts until the 7-day age check is
  /// decided (BRQ-13 A7).
  static ActionDurationRange? durationOf(
    CaseActionType type, {
    bool suspectedMinor = false,
  }) => switch (type) {
    CaseActionType.restrict => restrictDuration,
    CaseActionType.suspend => suspectedMinor ? null : suspendDuration,
    _ => null,
  };

  /// What is wrong with [request]; empty when it can be sent. A rule code
  /// that is not P1 to P19 or R1 to R17 counts as missing.
  static Set<ActionFieldError> validate(
    ActionRequest request, {
    ActionDurationRange? durationOverride,
  }) {
    final errors = <ActionFieldError>{};
    if (needsRuleAndReason(request.type)) {
      if (ModerationRule.byCode(request.ruleCode) == null) {
        errors.add(ActionFieldError.ruleMissing);
      }
      if ((request.reason ?? '').trim().isEmpty) {
        errors.add(ActionFieldError.reasonMissing);
      }
    }
    if (request.type == CaseActionType.restrict &&
        request.restrictionKind == null) {
      errors.add(ActionFieldError.restrictionKindMissing);
    }
    if (isEventDecision(request.type) && request.reviewRound == null) {
      errors.add(ActionFieldError.reviewRoundMissing);
    }
    final range =
        durationOverride ??
        durationOf(request.type, suspectedMinor: request.isSuspectedMinor);
    if (range != null) {
      final days = request.durationDays;
      if (days == null || !range.contains(days)) {
        errors.add(ActionFieldError.durationInvalid);
      }
    }
    return errors;
  }
}
