// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/case/data/datasources/appeal_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/datasources/case_remote_data_source.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_appeals.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_actions.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_reply_remote_data_source.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for `admin_reports_decide_appeal` until the reports
/// backend exists. It plays the server: it checks the case
/// (`REPORT_CASE_NOT_FOUND`, `ADMIN_REPORT_NOT_AN_APPEAL`,
/// `ADMIN_REPORT_CASE_CLOSED`), the template
/// (`ADMIN_REPORT_TEMPLATE_NOT_FOUND`), the rule and reason
/// (`ADMIN_REPORT_RULE_REQUIRED`) and the 24-hour pause on an appeal of the
/// caller's own S1 decision (`ADMIN_REPORT_APPEAL_PAUSE_ACTIVE` with
/// `details.retry_at`, BRQ-13 A4), then keeps the decision in [FakeAppeals]:
/// the case is closed with the reply and the outcome. "Upheld" writes the
/// revert onto the case in [FakeCaseActions] (a restore that marks the
/// appealed action reverted, or a lifted automated decision, effective at
/// once, BRQ-11 AC9); an appeal of a case reply writes none, because the
/// reviewer then acts on the original case.
class FakeAppealRemoteDataSource implements AppealRemoteDataSource {
  FakeAppealRemoteDataSource(
    CaseRemoteDataSource cases,
    FakeAppeals appeals,
    FakeCaseActions actions,
    AdminStaffSessionContract session,
  ) : this.withClock(
        cases,
        DateTime.now,
        session,
        delay: const Duration(milliseconds: 300),
        appeals: appeals,
        actions: actions,
      );

  @visibleForTesting
  FakeAppealRemoteDataSource.withClock(
    this._cases,
    this._now,
    this._session, {
    this.delay = Duration.zero,
    FakeAppeals? appeals,
    FakeCaseActions? actions,
  }) : _appeals = appeals ?? FakeAppeals(),
       _actions = actions ?? FakeCaseActions();

  final CaseRemoteDataSource _cases;
  final DateTime Function() _now;
  final Duration delay;
  final FakeAppeals _appeals;
  final FakeCaseActions _actions;
  final AdminStaffSessionContract? _session;

  /// An appeal of the caller's own S1 decision waits this long (A4).
  static const pause = Duration(hours: 24);

  static const _staffFallback = AdminReportStaffRef(
    userId: 'fake-staff-moderator',
    displayName: 'Moderator',
    role: StaffRole.moderator,
  );

  static int _counter = 0;

  static const decideOp = 'moderation_appeal.decide';

  @override
  Future<AdminReportCaseResponse> decideAppeal({
    required String caseId,
    required AdminReportAppealDecisionRequest body,
  }) async {
    await FakeCallControl.instance.enter(decideOp);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final found = await _cases.getCase(caseId);
    if (found.kind != AdminReportCaseKind.appeal) {
      throw _error(409, 'ADMIN_REPORT_NOT_AN_APPEAL', caseId);
    }
    if (found.status == AdminReportCaseStatus.closed ||
        found.status == AdminReportCaseStatus.answered) {
      throw _error(409, 'ADMIN_REPORT_CASE_CLOSED', caseId);
    }
    final templateIds = [
      for (final template in FakeReplyRemoteDataSource.appealTemplates)
        template.templateId,
    ];
    if (!templateIds.contains(body.templateId)) {
      throw _error(422, 'ADMIN_REPORT_TEMPLATE_NOT_FOUND', caseId);
    }
    if (body.reason.trim().isEmpty) {
      throw _error(422, 'ADMIN_REPORT_RULE_REQUIRED', caseId);
    }
    if (body.replyText.trim().isEmpty) {
      throw _error(422, 'VALIDATION_ERROR', caseId);
    }
    final now = _now().toUtc();
    final staff = _session?.currentStaff;
    final decidedBy = found.appealSubject?.decidedBy;
    final retryAt = found.deadlines.createdAt.add(pause);
    if (staff != null &&
        decidedBy != null &&
        decidedBy.userId == staff.userId &&
        found.severity == AdminReportSeverity.s1 &&
        now.isBefore(retryAt)) {
      throw _error(
        409,
        'ADMIN_REPORT_APPEAL_PAUSE_ACTIVE',
        caseId,
        retryAt: retryAt,
      );
    }
    final by = staff == null
        ? _staffFallback
        : AdminReportStaffRef(
            userId: staff.userId,
            displayName: staff.displayName,
            role: _role(staff.role),
          );
    final upheld =
        body.appealOutcome ==
        AdminReportAppealDecisionRequestAppealOutcome.upheld;
    if (upheld) _revert(found, body, by, now);
    _appeals.save(
      caseId,
      FakeAppealResult(
        outcome: upheld
            ? AdminReportAppealOutcome.upheld
            : AdminReportAppealOutcome.rejected,
        ruleCode: body.ruleCode.value,
        reason: body.reason.trim(),
        text: body.replyText.trim(),
        repliedAt: now,
        repliedBy: by,
      ),
    );
    return _cases.getCase(caseId);
  }

  /// "Upheld" reverts the subject in the same transaction.
  void _revert(
    AdminReportCaseResponse found,
    AdminReportAppealDecisionRequest body,
    AdminReportStaffRef by,
    DateTime now,
  ) {
    final subject = found.appealSubject;
    if (subject == null) return;
    final id = 'fake-action-${now.microsecondsSinceEpoch}-${_counter++}';
    final automatedId = subject.automatedDecisionId;
    final actionId = subject.moderationActionId;
    final isAutomated =
        subject.subjectType ==
            AdminReportAppealSubjectSubjectType.automatedDecision &&
        automatedId != null;
    final isDecision =
        subject.subjectType ==
            AdminReportAppealSubjectSubjectType.moderationDecision &&
        actionId != null;
    if (!isAutomated && !isDecision) return;
    _actions.add(
      found.caseId,
      AdminReportActionResponse(
        moderationActionId: id,
        caseId: found.caseId,
        groupId: null,
        actorKind: AdminReportActionResponseActorKind.staff,
        actor: by,
        actionType: isAutomated
            ? AdminReportActionType.liftAutomatedDecision
            : AdminReportActionType.restore,
        restrictionKind: null,
        targetType: AdminReportActionTargetType.user,
        targetId: found.reporter?.userId ?? found.target.targetId ?? '',
        subject: found.reporter,
        ruleCode: body.ruleCode,
        reason: body.reason.trim(),
        severity: found.severity,
        isInterim: false,
        isSuspectedMinor: false,
        ageCheckDueAt: null,
        ageCheckOutcome: null,
        startsAt: now,
        endsAt: null,
        appealUntil: null,
        revertsActionId: isDecision ? actionId : null,
        revertedByActionId: null,
        automatedDecisionId: automatedId,
        evidenceRef: null,
        authorityOrderRef: null,
        expectedTargetState: null,
        reviewRound: null,
        restoreReason: LiftReason.appealUpheld,
        rejectedAt: null,
        rejectionReason: null,
        status: AdminReportActionStatus.active,
        createdAt: now,
      ),
    );
    if (isAutomated) {
      _appeals.lift(
        automatedId,
        FakeLiftedDecision(liftedAt: now, reason: LiftReason.appealUpheld),
      );
    } else if (isDecision) {
      _actions.revert(actionId, id);
    }
  }

  static StaffRole _role(AdminStaffRole role) => switch (role) {
    AdminStaffRole.superAdmin => StaffRole.superAdmin,
    AdminStaffRole.admin => StaffRole.admin,
    AdminStaffRole.moderator => StaffRole.moderator,
    AdminStaffRole.support => StaffRole.support,
  };

  DioException _error(
    int status,
    String code,
    String caseId, {
    DateTime? retryAt,
  }) => fakeAdminApiError(
    path: '/v1/admin/reports/cases/$caseId/appeal-decision',
    method: 'POST',
    statusCode: status,
    errorCode: code,
    retryAt: retryAt,
  );
}
