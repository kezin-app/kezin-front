// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/case/data/datasources/action_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/datasources/case_remote_data_source.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_appeals.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_actions.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_event_reviews.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for `admin_reports_create_action` until the reports
/// backend exists. It plays the server: it checks the rule and reason
/// (`ADMIN_REPORT_RULE_REQUIRED`), the duration
/// (`ADMIN_REPORT_DURATION_INVALID`), the case (`REPORT_CASE_NOT_FOUND`,
/// `ADMIN_REPORT_CASE_CLOSED`), the event state
/// (`ADMIN_REPORT_TARGET_STATE_CONFLICT`: the event of the seeded group
/// `group-1` was cancelled meanwhile, so an action that expects it
/// published conflicts) and a restore (`REPORT_DECISION_NOT_FOUND`,
/// `ADMIN_REPORT_ACTION_NOT_REVERTIBLE`,
/// `ADMIN_REPORT_ACTION_ALREADY_REVERTED`),
/// then keeps the action in [FakeCaseActions], so the fake case shows it. A
/// permanent ban on a case that is not S1 is scheduled 24 hours ahead (A5).
class FakeActionRemoteDataSource implements ActionRemoteDataSource {
  FakeActionRemoteDataSource(
    CaseRemoteDataSource cases,
    FakeCaseActions actions,
    FakeEventReviews eventReviews,
    FakeAppeals appeals,
    AdminStaffSessionContract session,
  ) : this.withClock(
        cases,
        DateTime.now,
        session,
        delay: const Duration(milliseconds: 300),
        actions: actions,
        eventReviews: eventReviews,
        appeals: appeals,
      );

  @visibleForTesting
  FakeActionRemoteDataSource.withClock(
    this._cases,
    this._now,
    this._session, {
    this.delay = Duration.zero,
    FakeCaseActions? actions,
    FakeEventReviews? eventReviews,
    FakeAppeals? appeals,
  }) : _actions = actions ?? FakeCaseActions(),
       _eventReviews = eventReviews ?? FakeEventReviews(),
       _appeals = appeals ?? FakeAppeals();

  final CaseRemoteDataSource _cases;
  final DateTime Function() _now;
  final Duration delay;
  final FakeCaseActions _actions;
  final FakeEventReviews _eventReviews;
  final FakeAppeals _appeals;
  final AdminStaffSessionContract? _session;

  static const _path = '/v1/admin/reports/actions';
  static const _coolingPeriod = Duration(hours: 24);
  static const _staffFallback = AdminReportStaffRef(
    userId: 'fake-staff-moderator',
    displayName: 'Moderator',
    role: StaffRole.moderator,
  );

  /// The seeded event whose state differs from what the case shows.
  static const changedEventTargetId = 'fake-target-group-1';

  static const createOp = 'moderation_action.create';
  static const getOp = 'moderation_action.get';

  @override
  Future<AdminReportActionResponse> getAction(String actionId) async {
    await FakeCallControl.instance.enter(getOp);
    // Reading the case below takes the fake server's answer time.
    // A seeded action is named after its case.
    final caseId =
        _actions.caseIdOf(actionId) ??
        actionId.replaceFirst('fake-action-', '');
    final found = await _cases.getCase(caseId);
    for (final action in found.actions) {
      if (action.moderationActionId == actionId) return action;
    }
    throw _error(404, 'REPORT_DECISION_NOT_FOUND');
  }

  @override
  Future<AdminReportActionResponse> createAction(
    AdminReportActionCreateRequest request,
  ) async {
    await FakeCallControl.instance.enter(createOp);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final caseId = request.caseId;
    if (caseId == null) {
      if (request.authorityOrderRef == null) {
        throw _error(422, 'ADMIN_REPORT_CASE_REQUIRED');
      }
      return _write(request, null, null);
    }
    final found = await _cases.getCase(caseId);
    if (found.status == AdminReportCaseStatus.closed) {
      throw _error(409, 'ADMIN_REPORT_CASE_CLOSED');
    }
    _validate(request);
    // A ban on a case needs a severity set by staff at triage (A5, D-39).
    if (request.actionType == AdminReportActionType.ban &&
        found.triagedAt == null) {
      throw _error(409, 'ADMIN_REPORT_TRIAGE_REQUIRED');
    }
    final reverted = _reverted(request, found);
    final lifted = _lifted(request);
    final expected = request.expectedTargetState;
    final isDecision =
        request.actionType == AdminReportActionType.approveEvent ||
        request.actionType == AdminReportActionType.declineEvent;
    if (isDecision) {
      _checkEventDecision(request, found);
    } else if (request.targetType == AdminReportActionTargetType.event &&
        expected != null &&
        expected != _eventState(request.targetId)) {
      throw _error(409, 'ADMIN_REPORT_TARGET_STATE_CONFLICT');
    }
    final written = _write(request, found, reverted);
    if (lifted != null) {
      _appeals.lift(
        lifted,
        FakeLiftedDecision(
          liftedAt: written.createdAt,
          reason: request.restoreReason ?? LiftReason.moderatorLifted,
        ),
      );
    }
    if (isDecision) {
      _eventReviews.decide(request.targetId, request.actionType);
    }
    return written;
  }

  /// The event decision of an `event_review` case: the event must still be
  /// in the state and the round the moderator saw, and still undecided
  /// (`ADMIN_REPORT_TARGET_STATE_CONFLICT`; adversary F8). An approval of
  /// an auto-approved event only closes its post-publication review.
  void _checkEventDecision(
    AdminReportActionCreateRequest request,
    AdminReportCaseResponse found,
  ) {
    final eventId = request.targetId;
    final spec = _eventReviews.specOf(eventId);
    if (found.kind != AdminReportCaseKind.eventReview ||
        request.targetType != AdminReportActionTargetType.event ||
        spec == null) {
      throw _error(422, 'ADMIN_REPORT_TARGET_TYPE_MISMATCH');
    }
    final round = request.reviewRound;
    if (round == null) throw _error(422, 'VALIDATION_ERROR');
    if (_eventReviews.isDecided(eventId) ||
        round != spec.round ||
        request.expectedTargetState != _eventReviews.stateOf(eventId)) {
      throw _error(409, 'ADMIN_REPORT_TARGET_STATE_CONFLICT');
    }
  }

  EventState _eventState(String targetId) {
    if (_eventReviews.specOf(targetId) != null) {
      return _eventReviews.stateOf(targetId);
    }
    return targetId == changedEventTargetId
        ? EventState.cancelled
        : EventState.published;
  }

  void _validate(AdminReportActionCreateRequest request) {
    final type = request.actionType;
    final needsRule =
        type != AdminReportActionType.approveEvent &&
        type != AdminReportActionType.restore;
    final reason = request.reason?.trim() ?? '';
    if (needsRule && (request.ruleCode == null || reason.isEmpty)) {
      throw _error(422, 'ADMIN_REPORT_RULE_REQUIRED');
    }
    final days = request.durationDays;
    final range = switch (type) {
      AdminReportActionType.restrict => (7, 30),
      AdminReportActionType.suspend => (7, 90),
      _ => null,
    };
    if (range != null && (days == null || days < range.$1 || days > range.$2)) {
      throw _error(422, 'ADMIN_REPORT_DURATION_INVALID');
    }
    if (type == AdminReportActionType.restrict &&
        request.restrictionKind == null) {
      throw _error(422, 'VALIDATION_ERROR');
    }
    if (request.isSuspectedMinor && type != AdminReportActionType.suspend) {
      throw _error(422, 'VALIDATION_ERROR');
    }
  }

  /// The action a restore reverts; throws when it cannot.
  AdminReportActionResponse? _reverted(
    AdminReportActionCreateRequest request,
    AdminReportCaseResponse found,
  ) {
    if (request.actionType != AdminReportActionType.restore) return null;
    final id = request.revertsActionId;
    for (final action in found.actions) {
      if (action.moderationActionId != id) continue;
      if (action.status == AdminReportActionStatus.reverted) {
        throw _error(409, 'ADMIN_REPORT_ACTION_ALREADY_REVERTED');
      }
      final revertible =
          (action.status == AdminReportActionStatus.active ||
              action.status == AdminReportActionStatus.scheduled) &&
          action.actionType != AdminReportActionType.restore &&
          action.actionType != AdminReportActionType.warn &&
          action.actionType != AdminReportActionType.approveEvent &&
          action.actionType != AdminReportActionType.declineEvent &&
          action.actionType != AdminReportActionType.liftAutomatedDecision;
      if (!revertible) {
        throw _error(409, 'ADMIN_REPORT_ACTION_NOT_REVERTIBLE');
      }
      return action;
    }
    throw _error(404, 'REPORT_DECISION_NOT_FOUND');
  }

  /// The automated decision a `lift_automated_decision` lifts; throws when it
  /// cannot (`REPORT_AUTOMATED_DECISION_NOT_FOUND`,
  /// `ADMIN_REPORT_ACTION_ALREADY_REVERTED`).
  String? _lifted(AdminReportActionCreateRequest request) {
    if (request.actionType != AdminReportActionType.liftAutomatedDecision) {
      return null;
    }
    final id = request.automatedDecisionId;
    if (id == null || !FakeAppeals.isKnownAutomatedId(id)) {
      throw _error(404, 'REPORT_AUTOMATED_DECISION_NOT_FOUND');
    }
    if (_appeals.liftOf(id) != null) {
      throw _error(409, 'ADMIN_REPORT_ACTION_ALREADY_REVERTED');
    }
    return id;
  }

  AdminReportActionResponse _write(
    AdminReportActionCreateRequest request,
    AdminReportCaseResponse? found,
    AdminReportActionResponse? reverted,
  ) {
    final now = _now().toUtc();
    final type = request.actionType;
    // A ban on a case takes the triaged severity of the case.
    final severity = type == AdminReportActionType.ban && found != null
        ? found.severity
        : request.severity ?? found?.severity;
    final scheduled =
        type == AdminReportActionType.ban && severity != AdminReportSeverity.s1;
    final startsAt = scheduled ? now.add(_coolingPeriod) : now;
    final days = request.durationDays;
    final id = 'fake-action-${now.microsecondsSinceEpoch}-${_counter++}';
    final staff = _session?.currentStaff;
    final action = AdminReportActionResponse(
      moderationActionId: id,
      caseId: request.caseId,
      groupId: found?.group?.groupId,
      actorKind: AdminReportActionResponseActorKind.staff,
      actor: staff == null
          ? _staffFallback
          : AdminReportStaffRef(
              userId: staff.userId,
              displayName: staff.displayName,
              role: _role(staff.role),
            ),
      actionType: type,
      restrictionKind: request.restrictionKind,
      targetType: reverted?.targetType ?? request.targetType,
      targetId: reverted?.targetId ?? request.targetId,
      subject: found?.target.owner,
      ruleCode: request.ruleCode,
      reason: request.reason?.trim().isEmpty ?? true ? null : request.reason,
      severity: severity,
      isInterim: request.isInterim,
      isSuspectedMinor: request.isSuspectedMinor,
      ageCheckDueAt: request.isSuspectedMinor
          ? now.add(FakeCaseActions.ageCheckWindow)
          : null,
      ageCheckOutcome: null,
      startsAt: startsAt,
      endsAt: days == null ? null : startsAt.add(Duration(days: days)),
      appealUntil: null,
      revertsActionId: request.revertsActionId,
      revertedByActionId: null,
      automatedDecisionId: request.automatedDecisionId,
      evidenceRef: request.evidenceRef,
      authorityOrderRef: request.authorityOrderRef,
      expectedTargetState: request.expectedTargetState,
      reviewRound: request.reviewRound,
      restoreReason: request.restoreReason,
      rejectedAt: null,
      rejectionReason: null,
      status: scheduled
          ? AdminReportActionStatus.scheduled
          : AdminReportActionStatus.active,
      createdAt: now,
    );
    final caseId = request.caseId;
    if (caseId != null) _actions.add(caseId, action);
    final revertedId = reverted?.moderationActionId;
    if (revertedId != null) _actions.revert(revertedId, id);
    return action;
  }

  static int _counter = 0;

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
