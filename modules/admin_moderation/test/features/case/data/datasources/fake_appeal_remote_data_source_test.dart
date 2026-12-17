import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/queue/data/models/queue_remote_request.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_appeals.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_actions.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_action_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_appeal_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_automated_decision_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_case_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_reply_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/queue/data/datasources/fake_queue_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

class _MockSession extends Mock implements AdminStaffSessionContract {}

Map<String, Object?>? _details(Object? body) {
  if (body is! Map<String, Object?>) return null;
  final details = body['details'];
  return details is Map<String, Object?> ? details : null;
}

AdminReportAppealDecisionRequest _decision({
  AdminReportAppealDecisionRequestAppealOutcome outcome =
      AdminReportAppealDecisionRequestAppealOutcome.upheld,
  String reason = "The photo is the user's own.",
  String template = FakeReplyRemoteDataSource.appealUpheldTemplateId,
  String text = 'We reversed the decision.',
}) => AdminReportAppealDecisionRequest(
  appealOutcome: outcome,
  ruleCode: const AdminReportRuleCode('R6'),
  reason: reason,
  templateId: template,
  replyText: text,
);

AdminReportActionCreateRequest _lift(String? decisionId, {String? reason}) =>
    AdminReportActionCreateRequest(
      caseId: 'case-C-2026-0441',
      actionType: AdminReportActionType.liftAutomatedDecision,
      targetType: AdminReportActionTargetType.user,
      targetId: 'fake-user',
      ruleCode: const AdminReportRuleCode('R6'),
      reason: reason ?? 'The count was wrong.',
      severity: null,
      restrictionKind: null,
      durationDays: null,
      isInterim: false,
      isSuspectedMinor: false,
      revertsActionId: null,
      automatedDecisionId: decisionId,
      evidenceRef: null,
      authorityOrderRef: null,
      expectedTargetState: null,
      reviewRound: null,
      restoreReason: LiftReason.moderatorLifted,
    );

void main() {
  // A Friday, 10:00 UTC, like the other fakes' tests.
  final now = DateTime.utc(2026, 11, 27, 10);
  late FakeAppeals appeals;
  late FakeCaseRemoteDataSource cases;
  late FakeAppealRemoteDataSource decide;
  late FakeAutomatedDecisionRemoteDataSource automated;
  late FakeActionRemoteDataSource actions;
  late FakeQueueRemoteDataSource queue;
  late _MockSession session;

  AdminCurrentStaff staff(String id, AdminStaffRole role) => AdminCurrentStaff(
    userId: id,
    email: '$id@example.test',
    displayName: id,
    role: role,
  );

  setUp(() {
    appeals = FakeAppeals();
    final written = FakeCaseActions();
    session = _MockSession();
    when(() => session.currentStaff).thenReturn(
      staff('fake-staff-moderator', AdminStaffRole.moderator),
    );
    cases = FakeCaseRemoteDataSource.withClock(
      () => now,
      actions: written,
      appeals: appeals,
    );
    decide = FakeAppealRemoteDataSource.withClock(
      cases,
      () => now,
      session,
      appeals: appeals,
      actions: written,
    );
    automated = FakeAutomatedDecisionRemoteDataSource.withClock(
      () => now,
      appeals: appeals,
    );
    actions = FakeActionRemoteDataSource.withClock(
      cases,
      () => now,
      session,
      actions: written,
      appeals: appeals,
    );
    queue = FakeQueueRemoteDataSource.withClock(() => now, appeals: appeals);
  });

  Future<void> expectCode(
    Future<Object?> call,
    int status,
    String code,
  ) => expectLater(
    call,
    throwsA(
      isA<DioException>()
          .having((e) => e.response?.statusCode, 'status', status)
          .having(
            (e) => _details(e.response?.data)?['error_code'],
            'code',
            code,
          ),
    ),
  );

  test('the seeded appeals say what they contest and who decided', () async {
    final objection = await cases.getCase('case-C-2026-0441');
    final decision = await cases.getCase('case-C-2026-0451');
    final own = await cases.getCase('case-C-2026-0452');
    final reply = await cases.getCase('case-C-2026-0453');

    expect(objection.kind, AdminReportCaseKind.appeal);
    expect(
      objection.appealSubject?.subjectType,
      AdminReportAppealSubjectSubjectType.automatedDecision,
    );
    expect(objection.appealSubject?.decidedBy, isNull);
    expect(
      decision.appealSubject?.subjectType,
      AdminReportAppealSubjectSubjectType.moderationDecision,
    );
    expect(decision.appealSubject?.decidedBy?.userId, 'fake-staff-admin');
    expect(own.appealSubject?.decidedBy?.userId, 'fake-staff-moderator');
    expect(
      reply.appealSubject?.subjectType,
      AdminReportAppealSubjectSubjectType.caseReply,
    );
    expect(decision.deadlines.targetDueAt, isNotNull);
  });

  test('every user has three automated decisions, newest first', () async {
    final page = await automated.listForUser('fake-user-aigerim');

    expect(page.items.map((d) => d.decisionType), [
      AdminReportAutomatedDecisionDecisionType.eventAutoHide,
      AdminReportAutomatedDecisionDecisionType.invitationCooldown,
      AdminReportAutomatedDecisionDecisionType.approvalOnlyJoining,
    ]);
    expect(
      page.items.every(
        (d) => d.status == AdminReportAutomatedDecisionStatus.applied,
      ),
      isTrue,
    );
  });

  test('an upheld objection lifts the automated decision at once', () async {
    final before = await cases.getCase('case-C-2026-0441');
    final userId = before.reporter?.userId ?? '';

    final closed = await decide.decideAppeal(
      caseId: 'case-C-2026-0441',
      body: _decision(),
    );

    expect(closed.status, AdminReportCaseStatus.closed);
    expect(closed.appealOutcome, AdminReportAppealOutcome.upheld);
    expect(closed.reply?.replyText, 'We reversed the decision.');
    expect(closed.timeline.last.status, AdminReportCaseStatus.closed);
    expect(
      closed.actions.single.actionType,
      AdminReportActionType.liftAutomatedDecision,
    );
    expect(closed.actions.single.restoreReason, LiftReason.appealUpheld);
    final page = await automated.listForUser(userId);
    final lifted = page.items.firstWhere(
      (d) => d.automatedDecisionId == FakeAppeals.automatedIdOf(userId, 1),
    );
    expect(lifted.status, AdminReportAutomatedDecisionStatus.lifted);
    expect(lifted.liftReason, LiftReason.appealUpheld);
    expect(lifted.liftedAt, now);
    final open = await queue.listQueue(
      const QueueRemoteRequest(
        pageNumber: 1,
        limit: 100,
        sortKey: 'legal_due_at',
        sortingMethod: AdminUsersListAccountDeletionsSortingMethod.asc,
        caseKind: [AdminReportCaseKind.appeal],
      ),
    );
    expect(
      open.items.map((item) => item.caseNumber),
      isNot(contains('C-2026-0441')),
    );
  });

  test('an upheld appeal of a decision restores it', () async {
    final closed = await decide.decideAppeal(
      caseId: 'case-C-2026-0451',
      body: _decision(),
    );

    expect(closed.appealOutcome, AdminReportAppealOutcome.upheld);
    expect(closed.actions.single.actionType, AdminReportActionType.restore);
    expect(
      closed.actions.single.revertsActionId,
      'fake-action-case-C-2026-0431',
    );
    final original = await cases.getCase('case-C-2026-0431');
    expect(
      original.actions.single.status,
      AdminReportActionStatus.reverted,
    );
  });

  test('a rejected appeal keeps the subject and is answered', () async {
    final closed = await decide.decideAppeal(
      caseId: 'case-C-2026-0451',
      body: _decision(
        outcome: AdminReportAppealDecisionRequestAppealOutcome.rejected,
        template: FakeReplyRemoteDataSource.appealRejectedTemplateId,
      ),
    );

    expect(closed.status, AdminReportCaseStatus.closed);
    expect(closed.appealOutcome, AdminReportAppealOutcome.rejected);
    expect(closed.actions, isEmpty);
    expect(closed.reply, isNotNull);
    final original = await cases.getCase('case-C-2026-0431');
    expect(original.actions.single.status, AdminReportActionStatus.active);
  });

  test('an appeal of a reply writes no revert', () async {
    final closed = await decide.decideAppeal(
      caseId: 'case-C-2026-0453',
      body: _decision(),
    );

    expect(closed.appealOutcome, AdminReportAppealOutcome.upheld);
    expect(closed.actions, isEmpty);
  });

  test('a decided appeal cannot be decided again', () async {
    await decide.decideAppeal(caseId: 'case-C-2026-0451', body: _decision());

    await expectCode(
      decide.decideAppeal(caseId: 'case-C-2026-0451', body: _decision()),
      409,
      'ADMIN_REPORT_CASE_CLOSED',
    );
  });

  test('the own S1 decision of the moderator waits 24 hours', () async {
    DioException? dio;
    try {
      await decide.decideAppeal(caseId: 'case-C-2026-0452', body: _decision());
    } on DioException catch (e) {
      dio = e;
    }

    expect(dio, isNotNull);
    final details = _details(dio?.response?.data);
    expect(dio?.response?.statusCode, 409);
    expect(details?['error_code'], 'ADMIN_REPORT_APPEAL_PAUSE_ACTIVE');
    final filed = (await cases.getCase('case-C-2026-0452')).deadlines.createdAt;
    expect(
      DateTime.parse('${details?['retry_at']}'),
      filed.add(const Duration(hours: 24)),
    );
    expect((await cases.getCase('case-C-2026-0452')).reply, isNull);
  });

  test('another moderator decides the same appeal at once', () async {
    when(() => session.currentStaff).thenReturn(
      staff('fake-staff-admin', AdminStaffRole.admin),
    );

    final closed = await decide.decideAppeal(
      caseId: 'case-C-2026-0452',
      body: _decision(),
    );

    expect(closed.status, AdminReportCaseStatus.closed);
  });

  test('a case that is not an appeal, an unknown template, a blank reason', () {
    return Future.wait([
      expectCode(
        decide.decideAppeal(caseId: 'case-C-2026-0412', body: _decision()),
        409,
        'ADMIN_REPORT_NOT_AN_APPEAL',
      ),
      expectCode(
        decide.decideAppeal(
          caseId: 'case-C-2026-0451',
          body: _decision(template: 'nope'),
        ),
        422,
        'ADMIN_REPORT_TEMPLATE_NOT_FOUND',
      ),
      expectCode(
        decide.decideAppeal(
          caseId: 'case-C-2026-0451',
          body: _decision(reason: '  '),
        ),
        422,
        'ADMIN_REPORT_RULE_REQUIRED',
      ),
      expectCode(
        decide.decideAppeal(caseId: 'case-nope', body: _decision()),
        404,
        'REPORT_CASE_NOT_FOUND',
      ),
    ]);
  });

  test(
    'lifting an automated decision marks it lifted by a moderator',
    () async {
      final id = FakeAppeals.automatedIdOf('fake-user', 2);

      final action = await actions.createAction(_lift(id));

      expect(action.actionType, AdminReportActionType.liftAutomatedDecision);
      expect(action.automatedDecisionId, id);
      final page = await automated.listForUser('fake-user');
      final lifted = page.items.firstWhere((d) => d.automatedDecisionId == id);
      expect(lifted.status, AdminReportAutomatedDecisionStatus.lifted);
      expect(lifted.liftReason, LiftReason.moderatorLifted);
    },
  );

  test('a lift needs a known decision, a reason and happens once', () async {
    final id = FakeAppeals.automatedIdOf('fake-user', 1);
    await actions.createAction(_lift(id));

    await expectCode(
      actions.createAction(_lift(id)),
      409,
      'ADMIN_REPORT_ACTION_ALREADY_REVERTED',
    );
    await expectCode(
      actions.createAction(_lift('missing')),
      404,
      'REPORT_AUTOMATED_DECISION_NOT_FOUND',
    );
    await expectCode(
      actions.createAction(_lift(null)),
      404,
      'REPORT_AUTOMATED_DECISION_NOT_FOUND',
    );
    await expectCode(
      actions.createAction(
        _lift(FakeAppeals.automatedIdOf('fake-user', 2), reason: ' '),
      ),
      422,
      'ADMIN_REPORT_RULE_REQUIRED',
    );
  });
}
