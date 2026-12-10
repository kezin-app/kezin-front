import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/case/data/models/case_list_remote_request.dart';
import 'package:admin_moderation/src/features/queue/data/models/queue_remote_request.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_actions.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_assignments.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_replies.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_triage.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_case_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_reply_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/queue/data/datasources/fake_queue_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

String? _errorCode(Object? body) {
  if (body is! Map<String, Object?>) return null;
  final details = body['details'];
  return details is Map<String, Object?>
      ? details['error_code'] as String?
      : null;
}

AdminReportReplyRequest _request({
  AdminReportOutcome outcome = AdminReportOutcome.noViolationFound,
  String templateId = FakeReplyRemoteDataSource.noViolationTemplateId,
  String text = 'We reviewed your report.',
  bool toGroup = false,
  bool badFaith = false,
}) => AdminReportReplyRequest(
  outcome: outcome,
  templateId: templateId,
  replyText: text,
  applyToGroup: toGroup,
  isBadFaith: badFaith,
);

void main() {
  // A Friday, 10:00 UTC, like the other fakes' tests.
  final now = DateTime.utc(2026, 11, 27, 10);
  late FakeCaseReplies replies;
  late FakeCaseTriage triage;
  late FakeCaseAssignments assignments;
  late FakeCaseRemoteDataSource cases;
  late FakeReplyRemoteDataSource fake;

  setUp(() {
    replies = FakeCaseReplies();
    triage = FakeCaseTriage();
    assignments = FakeCaseAssignments();
    cases = FakeCaseRemoteDataSource.withClock(
      () => now,
      assignments: assignments,
      triage: triage,
      actions: FakeCaseActions(),
      replies: replies,
    );
    fake = FakeReplyRemoteDataSource.withClock(
      cases,
      () => now,
      null,
      replies: replies,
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

  test('the reporter templates come with their outcomes', () async {
    final page = await fake.listTemplates(
      AdminReportTemplatePurpose.reporterReply,
    );

    expect(page.items.map((t) => t.outcome), [
      AdminReportReplyTemplateOutcome.actionTaken,
      AdminReportReplyTemplateOutcome.noViolationFound,
      null,
    ]);
    expect(page.items.first.body, contains('{case_number}'));
  });

  test('the appeal templates come with upheld and rejected outcomes', () async {
    final page = await fake.listTemplates(
      AdminReportTemplatePurpose.appealReply,
    );

    expect(page.items.map((t) => t.outcome), [
      AdminReportReplyTemplateOutcome.upheld,
      AdminReportReplyTemplateOutcome.rejected,
      null,
    ]);
    expect(
      page.items.every(
        (t) => t.purpose == AdminReportTemplatePurpose.appealReply,
      ),
      isTrue,
    );
  });

  test('a reply answers the case with the text and the appeal date', () async {
    final answered = await fake.replyToCase(
      caseId: 'case-C-2026-0412',
      body: _request(badFaith: true),
    );

    expect(answered.status, AdminReportCaseStatus.answered);
    expect(answered.outcome, AdminReportOutcome.noViolationFound);
    expect(answered.isBadFaith, isTrue);
    expect(answered.reply?.replyText, 'We reviewed your report.');
    expect(
      answered.reply?.appealUntil,
      now.add(const Duration(days: 14)),
    );
    expect(answered.timeline.last.status, AdminReportCaseStatus.answered);
  });

  test('an answered case leaves the queue', () async {
    final queue = FakeQueueRemoteDataSource.withClock(
      () => now,
      assignments: assignments,
      triage: triage,
      replies: replies,
    );
    const request = QueueRemoteRequest(
      pageNumber: 1,
      limit: 100,
      sortKey: 'legal_due_at',
      sortingMethod: AdminUsersListAccountDeletionsSortingMethod.asc,
    );
    final before = await queue.listQueue(request);
    expect(
      before.items.map((i) => i.caseNumber),
      contains('C-2026-0412'),
    );

    await fake.replyToCase(caseId: 'case-C-2026-0412', body: _request());

    final after = await queue.listQueue(request);
    expect(
      after.items.map((i) => i.caseNumber),
      isNot(contains('C-2026-0412')),
    );
    expect(after.items.length, before.items.length - 1);
  });

  test('action taken needs an action on the case', () async {
    final body = _request(
      outcome: AdminReportOutcome.actionTaken,
      templateId: FakeReplyRemoteDataSource.actionTakenTemplateId,
    );

    await expectStatus(
      fake.replyToCase(caseId: 'case-C-2026-0412', body: body),
      409,
      'ADMIN_REPORT_ACTION_REQUIRED',
    );
    // The seeded C-2026-0431 has its interim measure.
    final answered = await fake.replyToCase(
      caseId: 'case-C-2026-0431',
      body: body,
    );
    expect(answered.outcome, AdminReportOutcome.actionTaken);
  });

  test('a case answered once cannot be answered again', () async {
    await fake.replyToCase(caseId: 'case-C-2026-0412', body: _request());

    await expectStatus(
      fake.replyToCase(caseId: 'case-C-2026-0412', body: _request()),
      409,
      'ADMIN_REPORT_REPLY_NOT_ALLOWED',
    );
  });

  test(
    'an appeal, a staff report and an event review are not answered here',
    () async {
      for (final id in [
        'case-C-2026-0441',
        'case-C-2026-0450',
        'case-C-2026-0445',
      ]) {
        await expectStatus(
          fake.replyToCase(caseId: id, body: _request()),
          409,
          'ADMIN_REPORT_REPLY_NOT_ALLOWED',
        );
      }
    },
  );

  test('an unknown template and an empty text are refused', () async {
    await expectStatus(
      fake.replyToCase(
        caseId: 'case-C-2026-0412',
        body: _request(templateId: 'nope'),
      ),
      422,
      'ADMIN_REPORT_TEMPLATE_NOT_FOUND',
    );
    await expectStatus(
      fake.replyToCase(
        caseId: 'case-C-2026-0412',
        body: _request(text: '  '),
      ),
      422,
      'VALIDATION_ERROR',
    );
  });

  test('an unknown case is not found', () async {
    await expectStatus(
      fake.replyToCase(caseId: 'nope', body: _request()),
      404,
      'REPORT_CASE_NOT_FOUND',
    );
  });

  test('a group reply answers every open member case, each stored', () async {
    final answered = await fake.replyToCase(
      caseId: 'case-group-1-2',
      body: _request(toGroup: true),
    );

    expect(answered.status, AdminReportCaseStatus.answered);
    final members = await cases.listCases(
      const CaseListRemoteRequest(
        pageNumber: 1,
        limit: 20,
        caseGroupId: 'group-1',
      ),
    );
    expect(members.items, hasLength(4));
    expect(
      members.items.every((m) => m.status == AdminReportCaseStatus.answered),
      isTrue,
    );
    expect(replies.of('case-group-1-1'), isNotNull);
    expect(replies.of('case-group-1-4'), isNotNull);
  });

  test('without the group flag only the case is answered', () async {
    await fake.replyToCase(caseId: 'case-group-1-2', body: _request());

    final members = await cases.listCases(
      const CaseListRemoteRequest(
        pageNumber: 1,
        limit: 20,
        caseGroupId: 'group-1',
      ),
    );
    expect(
      members.items.where((m) => m.status == AdminReportCaseStatus.answered),
      hasLength(1),
    );
  });

  test(
    'the queue item of a group leaves once every member is answered',
    () async {
      final queue = FakeQueueRemoteDataSource.withClock(
        () => now,
        assignments: assignments,
        triage: triage,
        replies: replies,
      );
      const request = QueueRemoteRequest(
        pageNumber: 1,
        limit: 100,
        sortKey: 'legal_due_at',
        sortingMethod: AdminUsersListAccountDeletionsSortingMethod.asc,
      );
      await fake.replyToCase(caseId: 'case-group-1-1', body: _request());
      final partly = await queue.listQueue(request);
      expect(partly.items.map((i) => i.caseGroupId), contains('group-1'));

      await fake.replyToCase(
        caseId: 'case-group-1-2',
        body: _request(toGroup: true),
      );
      final all = await queue.listQueue(request);
      expect(all.items.map((i) => i.caseGroupId), isNot(contains('group-1')));
    },
  );
}
