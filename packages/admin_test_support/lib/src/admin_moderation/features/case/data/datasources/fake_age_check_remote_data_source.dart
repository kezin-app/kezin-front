// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/case/data/datasources/age_check_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/datasources/case_remote_data_source.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_actions.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for `admin_reports_resolve_age_check` until the reports
/// backend exists. It plays the server: it finds the suspension
/// (`REPORT_DECISION_NOT_FOUND`), refuses one that is not a suspected-minor
/// suspension still waiting for its decision
/// (`ADMIN_REPORT_AGE_CHECK_NOT_PENDING`: decided, expired or restored) and a
/// missing rule or reason (`ADMIN_REPORT_RULE_REQUIRED`), then keeps the
/// outcome in [FakeCaseActions], so the fake case shows it. "Refuted" also
/// writes the `restore` that reverts the suspension (BRQ-13 A7).
class FakeAgeCheckRemoteDataSource implements AgeCheckRemoteDataSource {
  FakeAgeCheckRemoteDataSource(
    CaseRemoteDataSource cases,
    FakeCaseActions actions,
    AdminStaffSessionContract session,
  ) : this.withClock(
        cases,
        actions,
        DateTime.now,
        session,
        delay: const Duration(milliseconds: 300),
      );

  @visibleForTesting
  FakeAgeCheckRemoteDataSource.withClock(
    this._cases,
    this._actions,
    this._now,
    this._session, {
    this.delay = Duration.zero,
  });

  final CaseRemoteDataSource _cases;
  final FakeCaseActions _actions;
  final DateTime Function() _now;
  final AdminStaffSessionContract? _session;
  final Duration delay;

  static const _path = '/v1/admin/reports/actions/{id}/age-check';
  static const _staffFallback = AdminReportStaffRef(
    userId: 'fake-staff-moderator',
    displayName: 'Moderator',
    role: StaffRole.moderator,
  );

  static int _counter = 0;

  static const resolveOp = 'moderation_age_check.resolve';

  @override
  Future<AdminReportActionResponse> resolve({
    required String actionId,
    required AdminReportAgeCheckRequest body,
  }) async {
    await FakeCallControl.instance.enter(resolveOp);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final caseId = _caseOf(actionId);
    if (caseId == null) throw _error(404, 'REPORT_DECISION_NOT_FOUND');
    final found = await _cases.getCase(caseId);
    final action = found.actions
        .where((candidate) => candidate.moderationActionId == actionId)
        .firstOrNull;
    if (action == null || !action.isSuspectedMinor) {
      throw _error(404, 'REPORT_DECISION_NOT_FOUND');
    }
    if (action.ageCheckOutcome != null ||
        action.status != AdminReportActionStatus.active) {
      throw _error(409, 'ADMIN_REPORT_AGE_CHECK_NOT_PENDING');
    }
    if (body.reason.trim().isEmpty) {
      throw _error(422, 'ADMIN_REPORT_RULE_REQUIRED');
    }
    final refuted = body.outcome == AdminReportAgeCheckRequestOutcome.refuted;
    _actions.resolveAgeCheck(
      actionId,
      refuted
          ? AdminReportActionResponseAgeCheckOutcome.refuted
          : AdminReportActionResponseAgeCheckOutcome.confirmedMinor,
    );
    if (refuted) _writeRestore(caseId, action, body);
    final updated = (await _cases.getCase(caseId)).actions.firstWhere(
      (candidate) => candidate.moderationActionId == actionId,
    );
    return updated;
  }

  /// The case of a suspension: one written in this session, or a seeded one
  /// whose id carries its case.
  String? _caseOf(String actionId) {
    final written = _actions.caseIdOf(actionId);
    if (written != null) return written;
    const prefix = FakeCaseActions.suspectedMinorActionPrefix;
    return actionId.startsWith(prefix)
        ? actionId.substring(prefix.length)
        : null;
  }

  void _writeRestore(
    String caseId,
    AdminReportActionResponse suspension,
    AdminReportAgeCheckRequest body,
  ) {
    final now = _now().toUtc();
    final staff = _session?.currentStaff;
    final id =
        'fake-action-age-restore-${now.microsecondsSinceEpoch}-'
        '${_counter++}';
    _actions
      ..add(
        caseId,
        AdminReportActionResponse(
          moderationActionId: id,
          caseId: caseId,
          groupId: null,
          actorKind: AdminReportActionResponseActorKind.staff,
          actor: staff == null
              ? _staffFallback
              : AdminReportStaffRef(
                  userId: staff.userId,
                  displayName: staff.displayName,
                  role: _role(staff.role),
                ),
          actionType: AdminReportActionType.restore,
          restrictionKind: null,
          targetType: suspension.targetType,
          targetId: suspension.targetId,
          subject: suspension.subject,
          ruleCode: body.ruleCode,
          reason: body.reason,
          severity: suspension.severity,
          isInterim: false,
          isSuspectedMinor: false,
          ageCheckDueAt: null,
          ageCheckOutcome: null,
          startsAt: now,
          endsAt: null,
          appealUntil: null,
          revertsActionId: suspension.moderationActionId,
          revertedByActionId: null,
          automatedDecisionId: null,
          evidenceRef: body.evidenceRef,
          authorityOrderRef: null,
          expectedTargetState: null,
          reviewRound: null,
          restoreReason: LiftReason.moderatorLifted,
          rejectedAt: null,
          rejectionReason: null,
          status: AdminReportActionStatus.active,
          createdAt: now,
        ),
      )
      ..revert(suspension.moderationActionId, id);
  }

  static StaffRole _role(AdminStaffRole role) => switch (role) {
    AdminStaffRole.superAdmin => StaffRole.superAdmin,
    AdminStaffRole.admin => StaffRole.admin,
    AdminStaffRole.moderator => StaffRole.moderator,
    AdminStaffRole.support => StaffRole.support,
  };

  DioException _error(int status, String code) => fakeAdminApiError(
    path: _path,
    method: 'POST',
    statusCode: status,
    errorCode: code,
  );
}
