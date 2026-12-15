import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_actions.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_action_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_case_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

String? _errorCode(Object? body) {
  if (body is! Map<String, Object?>) return null;
  final details = body['details'];
  return details is Map<String, Object?>
      ? details['error_code'] as String?
      : null;
}

AdminReportActionCreateRequest _request(
  AdminReportActionType type, {
  String caseId = 'case-C-2026-0412',
  AdminReportActionTargetType targetType = AdminReportActionTargetType.event,
  String targetId = 'fake-target-case-C-2026-0412',
  String? rule = 'R6',
  String? reason = 'Harassment',
  int? days,
  AdminReportRestrictionKind? kind,
  String? revertsActionId,
  EventState? expected,
  bool interim = false,
}) => AdminReportActionCreateRequest(
  caseId: caseId,
  actionType: type,
  targetType: targetType,
  targetId: targetId,
  ruleCode: rule == null ? null : AdminReportRuleCode(rule),
  reason: reason,
  severity: null,
  restrictionKind: kind,
  durationDays: days,
  isInterim: interim,
  isSuspectedMinor: false,
  revertsActionId: revertsActionId,
  automatedDecisionId: null,
  evidenceRef: null,
  authorityOrderRef: null,
  expectedTargetState: expected,
  reviewRound: null,
);

void main() {
  // A Friday, 10:00 UTC, like the other fakes' tests.
  final now = DateTime.utc(2026, 11, 27, 10);
  late FakeCaseActions actions;
  late FakeCaseRemoteDataSource cases;
  late FakeActionRemoteDataSource fake;

  setUp(() {
    actions = FakeCaseActions();
    cases = FakeCaseRemoteDataSource.withClock(() => now, actions: actions);
    fake = FakeActionRemoteDataSource.withClock(
      cases,
      () => now,
      null,
      actions: actions,
    );
  });

  Future<void> expectStatus(Future<Object?> call, int status, String code) =>
      expectLater(
        call,
        throwsA(
          isA<DioException>()
              .having((e) => e.response?.statusCode, 'status', status)
              .having((e) => _errorCode(e.response?.data), 'code', code),
        ),
      );

  test('an action is written and the case shows it', () async {
    final written = await fake.createAction(
      _request(AdminReportActionType.hideContent, interim: true),
    );

    expect(written.status, AdminReportActionStatus.active);
    expect(written.isInterim, isTrue);
    expect(written.ruleCode?.value, 'R6');
    final detail = await cases.getCase('case-C-2026-0412');
    expect(detail.actions.map((a) => a.moderationActionId), [
      written.moderationActionId,
    ]);
  });

  test('a restrictive action without a rule or a reason is refused', () async {
    await expectStatus(
      fake.createAction(
        _request(AdminReportActionType.hideContent, rule: null),
      ),
      422,
      'ADMIN_REPORT_RULE_REQUIRED',
    );
    await expectStatus(
      fake.createAction(
        _request(AdminReportActionType.hideContent, reason: ' '),
      ),
      422,
      'ADMIN_REPORT_RULE_REQUIRED',
    );
  });

  test('restrict takes 7 to 30 days and suspend 7 to 90', () async {
    const kind = AdminReportRestrictionKind.approvalOnlyJoining;
    await expectStatus(
      fake.createAction(
        _request(AdminReportActionType.restrict, days: 31, kind: kind),
      ),
      422,
      'ADMIN_REPORT_DURATION_INVALID',
    );
    await expectStatus(
      fake.createAction(_request(AdminReportActionType.suspend, days: 91)),
      422,
      'ADMIN_REPORT_DURATION_INVALID',
    );
    final suspended = await fake.createAction(
      _request(AdminReportActionType.suspend, days: 90),
    );
    expect(suspended.endsAt, suspended.startsAt.add(const Duration(days: 90)));
  });

  test(
    'a permanent ban on a case that is not S1 is scheduled 24 hours ahead',
    () async {
      final ban = await fake.createAction(
        _request(AdminReportActionType.ban, caseId: 'case-C-2026-0450'),
      );
      expect(ban.status, AdminReportActionStatus.scheduled);
      expect(ban.startsAt, now.add(const Duration(hours: 24)));
    },
  );

  test('a permanent ban needs a triaged severity', () async {
    await expectStatus(
      fake.createAction(_request(AdminReportActionType.ban)),
      409,
      'ADMIN_REPORT_TRIAGE_REQUIRED',
    );
  });

  test('a permanent ban on an S1 case takes effect at once', () async {
    final opened = await fake.createAction(
      _request(AdminReportActionType.warn),
    );
    await cases.triageCase(
      caseId: opened.caseId ?? '',
      severity: AdminReportSeverity.s1,
      note: null,
    );
    final ban = await fake.createAction(
      _request(AdminReportActionType.ban),
    );
    expect(ban.status, AdminReportActionStatus.active);
    expect(ban.startsAt, now);
  });

  test('a restore reverts the earlier action, once', () async {
    final hidden = await fake.createAction(
      _request(AdminReportActionType.hideContent),
    );

    final restore = await fake.createAction(
      _request(
        AdminReportActionType.restore,
        rule: null,
        reason: null,
        revertsActionId: hidden.moderationActionId,
      ),
    );

    expect(restore.revertsActionId, hidden.moderationActionId);
    final detail = await cases.getCase('case-C-2026-0412');
    final earlier = detail.actions.firstWhere(
      (a) => a.moderationActionId == hidden.moderationActionId,
    );
    expect(earlier.status, AdminReportActionStatus.reverted);
    expect(earlier.revertedByActionId, restore.moderationActionId);
    await expectStatus(
      fake.createAction(
        _request(
          AdminReportActionType.restore,
          rule: null,
          reason: null,
          revertsActionId: hidden.moderationActionId,
        ),
      ),
      409,
      'ADMIN_REPORT_ACTION_ALREADY_REVERTED',
    );
  });

  test('the seeded interim action can be restored', () async {
    final restore = await fake.createAction(
      _request(
        AdminReportActionType.restore,
        caseId: 'case-C-2026-0431',
        targetType: AdminReportActionTargetType.avatar,
        rule: null,
        reason: null,
        revertsActionId: 'fake-action-case-C-2026-0431',
      ),
    );
    expect(restore.status, AdminReportActionStatus.active);
    final detail = await cases.getCase('case-C-2026-0431');
    expect(detail.actions.first.status, AdminReportActionStatus.reverted);
  });

  test('a warning or an unknown action cannot be restored', () async {
    final warning = await fake.createAction(
      _request(
        AdminReportActionType.warn,
        targetType: AdminReportActionTargetType.user,
      ),
    );
    await expectStatus(
      fake.createAction(
        _request(
          AdminReportActionType.restore,
          rule: null,
          reason: null,
          revertsActionId: warning.moderationActionId,
        ),
      ),
      409,
      'ADMIN_REPORT_ACTION_NOT_REVERTIBLE',
    );
    await expectStatus(
      fake.createAction(
        _request(
          AdminReportActionType.restore,
          rule: null,
          reason: null,
          revertsActionId: 'nope',
        ),
      ),
      404,
      'REPORT_DECISION_NOT_FOUND',
    );
  });

  test('an event that changed meanwhile is a conflict', () async {
    await expectStatus(
      fake.createAction(
        _request(
          AdminReportActionType.hideContent,
          caseId: 'case-group-1-1',
          targetId: 'fake-target-group-1',
          expected: EventState.published,
        ),
      ),
      409,
      'ADMIN_REPORT_TARGET_STATE_CONFLICT',
    );
    final accepted = await fake.createAction(
      _request(
        AdminReportActionType.hideContent,
        caseId: 'case-group-1-1',
        targetId: 'fake-target-group-1',
        expected: EventState.cancelled,
      ),
    );
    expect(accepted.expectedTargetState, EventState.cancelled);
  });

  test('an unknown case is not found', () async {
    await expectStatus(
      fake.createAction(
        _request(AdminReportActionType.warn, caseId: 'nope'),
      ),
      404,
      'REPORT_CASE_NOT_FOUND',
    );
  });

  test('an action without a case needs an authority order', () async {
    const request = AdminReportActionCreateRequest(
      caseId: null,
      actionType: AdminReportActionType.removeContent,
      targetType: AdminReportActionTargetType.event,
      targetId: 'event-1',
      ruleCode: AdminReportRuleCode('P1'),
      reason: 'Order',
      severity: null,
      restrictionKind: null,
      durationDays: null,
      isInterim: false,
      isSuspectedMinor: false,
      revertsActionId: null,
      automatedDecisionId: null,
      evidenceRef: null,
      authorityOrderRef: null,
      expectedTargetState: null,
      reviewRound: null,
    );
    await expectStatus(
      fake.createAction(request),
      422,
      'ADMIN_REPORT_CASE_REQUIRED',
    );
  });
}
