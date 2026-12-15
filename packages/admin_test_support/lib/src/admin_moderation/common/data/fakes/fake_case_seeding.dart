import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_actions.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_replies.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_triage.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_report_seed.dart';

/// Puts a seeded case in a state no seed has, for tests of what each status
/// shows (BRQ-13 4.6). The seeded stores are the ones the fake case data
/// source reads, so the case screen shows what is written here.
abstract final class FakeCaseSeeding {
  /// Moves [caseId] to [status] with [severity] (the severity the screen
  /// shows; a triaged S1 case without an interim measure is flagged).
  static void status(
    FakeCaseTriage triage,
    String caseId,
    AdminReportCaseStatus status, {
    AdminReportSeverity severity = AdminReportSeverity.s2,
    DateTime? targetDueAt,
  }) => triage.save(
    caseId,
    FakeTriageResult(
      severity: severity,
      status: status,
      targetDueAt: targetDueAt ?? DateTime.now().add(const Duration(days: 5)),
      // A case past "received" was triaged; a received one has only the
      // default of its category.
      triagedAt: status == AdminReportCaseStatus.received
          ? null
          : DateTime.now(),
    ),
  );

  /// Writes a reply for [caseId], so the case shows its reply and answers.
  static void reply(
    FakeCaseReplies replies,
    String caseId, {
    AdminReportOutcome outcome = AdminReportOutcome.actionTaken,
    String text = 'We have looked at your report and acted on it.',
  }) {
    final now = DateTime.now().toUtc();
    replies.save(
      caseId,
      FakeReplyResult(
        outcome: outcome,
        isBadFaith: false,
        text: text,
        repliedAt: now,
        repliedBy: FakeReportSeed.moderator,
        appealUntil: now.add(const Duration(days: 14)),
      ),
    );
  }

  /// Writes an action of [type] in [status] on [caseId].
  static AdminReportActionResponse action(
    FakeCaseActions actions,
    String caseId, {
    required AdminReportActionType type,
    required AdminReportActionStatus status,
    required String targetId,
    AdminReportActionTargetType targetType = AdminReportActionTargetType.user,
    bool isInterim = false,
    bool isSuspectedMinor = false,
    DateTime? ageCheckDueAt,
    DateTime? startsAt,
    DateTime? endsAt,
    DateTime? rejectedAt,
    String ruleCode = 'R6',
    String reason = 'Seeded for a test.',
    String? idSuffix,
  }) {
    final now = DateTime.now().toUtc();
    final written = AdminReportActionResponse(
      moderationActionId: 'fake-seeded-action-${idSuffix ?? type.name}-$caseId',
      caseId: caseId,
      groupId: null,
      actorKind: AdminReportActionResponseActorKind.staff,
      actor: FakeReportSeed.moderator,
      actionType: type,
      restrictionKind: null,
      targetType: targetType,
      targetId: targetId,
      subject: null,
      ruleCode: AdminReportRuleCode(ruleCode),
      reason: reason,
      severity: AdminReportSeverity.s2,
      isInterim: isInterim,
      isSuspectedMinor: isSuspectedMinor,
      ageCheckDueAt: ageCheckDueAt,
      ageCheckOutcome: null,
      startsAt: startsAt ?? now.subtract(const Duration(hours: 2)),
      endsAt: endsAt,
      appealUntil: null,
      revertsActionId: null,
      revertedByActionId: null,
      automatedDecisionId: null,
      evidenceRef: null,
      authorityOrderRef: null,
      expectedTargetState: null,
      reviewRound: null,
      restoreReason: null,
      rejectedAt: rejectedAt,
      rejectionReason: null,
      status: status,
      createdAt: now.subtract(const Duration(hours: 2)),
    );
    actions.add(caseId, written);
    return written;
  }
}
