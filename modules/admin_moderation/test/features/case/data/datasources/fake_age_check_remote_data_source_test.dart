import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_actions.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_age_check_remote_data_source.dart';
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

AdminReportAgeCheckRequest _request(
  AdminReportAgeCheckRequestOutcome outcome, {
  String reason = 'The proof was accepted.',
}) => AdminReportAgeCheckRequest(
  outcome: outcome,
  ruleCode: const AdminReportRuleCode('R2'),
  reason: reason,
  evidenceRef: null,
);

void main() {
  final now = DateTime.utc(2026, 11, 27, 10);
  late FakeCaseActions actions;
  late FakeCaseRemoteDataSource cases;
  late FakeAgeCheckRemoteDataSource source;

  const runningCase = 'case-C-2026-0490';
  const expiredCase = 'case-C-2026-0491';
  const prefix = FakeCaseActions.suspectedMinorActionPrefix;

  setUp(() {
    actions = FakeCaseActions();
    cases = FakeCaseRemoteDataSource.withClock(() => now, actions: actions);
    source = FakeAgeCheckRemoteDataSource.withClock(
      cases,
      actions,
      () => now,
      null,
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

  Future<AdminReportActionResponse> suspension(String caseId) async =>
      (await cases.getCase(caseId)).actions.firstWhere(
        (action) => action.isSuspectedMinor,
      );

  test('a seeded suspension has its 7-day check running', () async {
    final action = await suspension(runningCase);

    expect(action.ageCheckOutcome, isNull);
    expect(
      action.ageCheckDueAt?.difference(action.startsAt).inDays,
      FakeCaseActions.ageCheckWindow.inDays,
    );
    expect(action.status, AdminReportActionStatus.active);
  });

  test('a seeded check that ran 7 days without a decision expired', () async {
    final action = await suspension(expiredCase);

    expect(
      action.ageCheckOutcome,
      AdminReportActionResponseAgeCheckOutcome.expired,
    );
  });

  test('Refuted ends the check and restores the account', () async {
    final result = await source.resolve(
      actionId: '$prefix$runningCase',
      body: _request(AdminReportAgeCheckRequestOutcome.refuted),
    );

    expect(
      result.ageCheckOutcome,
      AdminReportActionResponseAgeCheckOutcome.refuted,
    );
    final detail = await cases.getCase(runningCase);
    final restore = detail.actions.firstWhere(
      (action) => action.actionType == AdminReportActionType.restore,
    );
    expect(restore.revertsActionId, '$prefix$runningCase');
    expect(
      detail.actions.firstWhere((action) => action.isSuspectedMinor).status,
      AdminReportActionStatus.reverted,
    );
  });

  test('Confirmed minor ends the check and writes no restore', () async {
    final result = await source.resolve(
      actionId: '$prefix$runningCase',
      body: _request(AdminReportAgeCheckRequestOutcome.confirmedMinor),
    );

    expect(
      result.ageCheckOutcome,
      AdminReportActionResponseAgeCheckOutcome.confirmedMinor,
    );
    final detail = await cases.getCase(runningCase);
    expect(
      detail.actions.any(
        (action) => action.actionType == AdminReportActionType.restore,
      ),
      isFalse,
    );
  });

  test('a check that was decided cannot be decided again', () async {
    await source.resolve(
      actionId: '$prefix$runningCase',
      body: _request(AdminReportAgeCheckRequestOutcome.refuted),
    );

    await expectStatus(
      source.resolve(
        actionId: '$prefix$runningCase',
        body: _request(AdminReportAgeCheckRequestOutcome.confirmedMinor),
      ),
      409,
      'ADMIN_REPORT_AGE_CHECK_NOT_PENDING',
    );
  });

  test('an expired check cannot be decided any more', () async {
    await expectStatus(
      source.resolve(
        actionId: '$prefix$expiredCase',
        body: _request(AdminReportAgeCheckRequestOutcome.refuted),
      ),
      409,
      'ADMIN_REPORT_AGE_CHECK_NOT_PENDING',
    );
  });

  test('an unknown suspension is not found', () async {
    await expectStatus(
      source.resolve(
        actionId: 'nope',
        body: _request(AdminReportAgeCheckRequestOutcome.refuted),
      ),
      404,
      'REPORT_DECISION_NOT_FOUND',
    );
  });

  test('a blank reason is refused', () async {
    await expectStatus(
      source.resolve(
        actionId: '$prefix$runningCase',
        body: _request(AdminReportAgeCheckRequestOutcome.refuted, reason: ' '),
      ),
      422,
      'ADMIN_REPORT_RULE_REQUIRED',
    );
  });
}
