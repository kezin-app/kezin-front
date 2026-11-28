import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/common/data/fakes/fake_case_assignments.dart';
import 'package:admin_moderation/src/common/data/fakes/fake_report_seed.dart';
import 'package:admin_moderation/src/features/case/data/datasources/fake_case_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/models/case_list_remote_request.dart';
import 'package:admin_moderation/src/features/queue/data/datasources/fake_queue_remote_data_source.dart';
import 'package:admin_moderation/src/features/queue/data/models/queue_remote_request.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

String? _errorCode(Object? body) {
  if (body is! Map<String, Object?>) return null;
  final details = body['details'];
  return details is Map<String, Object?>
      ? details['error_code'] as String?
      : null;
}

void main() {
  // A Friday, 10:00 UTC, like the queue fake's tests.
  final now = DateTime.utc(2026, 11, 27, 10);
  late FakeCaseAssignments assignments;
  late FakeCaseRemoteDataSource fake;
  late FakeQueueRemoteDataSource queue;

  setUp(() {
    assignments = FakeCaseAssignments();
    fake = FakeCaseRemoteDataSource.withClock(
      () => now,
      assignments: assignments,
    );
    queue = FakeQueueRemoteDataSource.withClock(
      () => now,
      assignments: assignments,
    );
  });

  Future<AdminReportQueueItemPageResponse> queuePage(int page) =>
      queue.listQueue(
        QueueRemoteRequest(
          pageNumber: page,
          limit: 100,
          sortKey: 'legal_due_at',
          sortingMethod: AdminUsersListAccountDeletionsSortingMethod.asc,
        ),
      );

  Future<void> expectStatus(Future<Object?> call, int status, String code) =>
      expectLater(
        call,
        throwsA(
          isA<DioException>()
              .having((e) => e.response?.statusCode, 'status', status)
              .having(
                (e) => _errorCode(e.response?.data),
                'code',
                code,
              ),
        ),
      );

  test(
    'every single case of the queue opens with the queue deadlines',
    () async {
      final items = (await queuePage(1)).items;
      final singles = items.where((i) => i.caseId != null).toList();
      expect(singles, isNotEmpty);

      for (final item in singles) {
        final detail = await fake.getCase(item.caseId ?? '');
        expect(detail.caseNumber, item.caseNumber);
        expect(detail.kind, item.caseKind);
        expect(detail.status, item.status);
        expect(detail.deadlines.legalDueAt, item.deadlines.legalDueAt);
        expect(detail.deadlines.isOverdue, item.deadlines.isOverdue);
        expect(detail.assignee?.userId, item.assignee?.userId);
      }
    },
  );

  test(
    'the overdue case has the server flag and the objection its Wednesday',
    () async {
      final overdue = await fake.getCase('case-C-2026-0412');
      expect(overdue.deadlines.isOverdue, isTrue);
      expect(overdue.deadlines.deadlineAlertedAt, isNotNull);

      final objection = await fake.getCase('case-C-2026-0441');
      expect(objection.kind, AdminReportCaseKind.appeal);
      expect(
        objection.deadlines.legalDueAt,
        FakeReportSeed.addWorkingDays(objection.deadlines.createdAt, 3),
      );
      expect(objection.deadlines.legalDueAt.weekday, DateTime.wednesday);
    },
  );

  test(
    'a case group opens as its member cases, each with its own deadline',
    () async {
      final page = await fake.listCases(
        const CaseListRemoteRequest(
          pageNumber: 1,
          limit: 20,
          caseGroupId: 'group-1',
        ),
      );

      expect(page.items, hasLength(4));
      expect(page.items.every((i) => i.caseGroupId == 'group-1'), isTrue);
      expect(page.items.map((i) => i.caseNumber).toSet(), hasLength(4));
      expect(page.items.map((i) => i.dueAt).toSet(), hasLength(4));
      expect(page.items.every((i) => i.reporter != null), isTrue);
      final member = await fake.getCase(page.items.first.caseId);
      expect(member.group?.memberCount, 4);
      expect(member.group?.kind, AdminReportGroupSummaryKind.target);
    },
  );

  test('an invitation file lists its seven one-tap reports', () async {
    final page = await fake.listCases(
      const CaseListRemoteRequest(
        pageNumber: 1,
        limit: 20,
        caseGroupId: 'file-1',
      ),
    );

    expect(page.items, hasLength(7));
    final member = await fake.getCase(page.items.first.caseId);
    expect(member.description, isNull);
    expect(member.group?.kind, AdminReportGroupSummaryKind.invitationSender);
  });

  test('prior cases of a reporter and of an owner are listed', () async {
    final detail = await fake.getCase('case-C-2026-0431');
    final reporterId = detail.reporter?.userId;
    final ownerId = detail.target.owner?.userId;
    expect(reporterId, isNotNull);
    expect(ownerId, isNotNull);

    final byReporter = await fake.listCases(
      CaseListRemoteRequest(
        pageNumber: 1,
        limit: 20,
        reporterUserId: reporterId,
      ),
    );
    final byOwner = await fake.listCases(
      CaseListRemoteRequest(
        pageNumber: 1,
        limit: 20,
        targetOwnerUserId: ownerId,
      ),
    );

    expect(
      byReporter.items.every((i) => i.reporter?.userId == reporterId),
      isTrue,
    );
    expect(byReporter.items.length, greaterThan(1));
    expect(
      byOwner.items.every((i) => i.targetOwner?.userId == ownerId),
      isTrue,
    );
    expect(detail.reporterHistory?.reportsFiled, byReporter.items.length);
    expect(detail.targetOwnerHistory?.casesAgainst, byOwner.items.length);
  });

  test('a case has a snapshot, evidence, signed urls and a timeline', () async {
    final detail = await fake.getCase('case-C-2026-0412');

    expect(detail.target.snapshot?.title, 'Sunset yoga');
    expect(detail.target.snapshot?.payload['place'], isNotNull);
    expect(detail.evidence, isNotEmpty);
    expect(detail.evidence.first.url, contains('signature'));
    expect(detail.timeline.first.status, AdminReportCaseStatus.received);
    expect((await fake.getCase('case-C-2026-0431')).actions, hasLength(1));
  });

  test('an unknown case is REPORT_CASE_NOT_FOUND (404)', () async {
    await expectStatus(fake.getCase('nope'), 404, 'REPORT_CASE_NOT_FOUND');
  });

  group('assignment', () {
    test('assigns, unassigns, and the queue shows it', () async {
      final assigned = await fake.assignCase(
        caseId: 'case-C-2026-0412',
        assigneeStaffId: FakeReportSeed.adminId,
      );
      expect(assigned.assignee?.userId, FakeReportSeed.adminId);
      final inQueue = (await queuePage(1)).items.firstWhere(
        (i) => i.caseId == 'case-C-2026-0412',
      );
      expect(inQueue.assignee?.userId, FakeReportSeed.adminId);

      final cleared = await fake.assignCase(
        caseId: 'case-C-2026-0412',
        assigneeStaffId: null,
      );
      expect(cleared.assignee, isNull);
      final again = (await queuePage(1)).items.firstWhere(
        (i) => i.caseId == 'case-C-2026-0412',
      );
      expect(again.assignee, isNull);
    });

    test(
      'assigning one case of a group assigns every member and the group',
      () async {
        final members = (await fake.listCases(
          const CaseListRemoteRequest(
            pageNumber: 1,
            limit: 20,
            caseGroupId: 'group-1',
          ),
        )).items;

        await fake.assignCase(
          caseId: members.first.caseId,
          assigneeStaffId: FakeReportSeed.adminId,
        );

        for (final member in members) {
          expect(
            (await fake.getCase(member.caseId)).assignee?.userId,
            FakeReportSeed.adminId,
          );
        }
        final group = (await queuePage(1)).items.firstWhere(
          (i) => i.caseGroupId == 'group-1',
        );
        expect(group.assignee?.userId, FakeReportSeed.adminId);
      },
    );

    test(
      'a person who is not staff is ADMIN_REPORT_ASSIGNEE_INVALID (422)',
      () async {
        await expectStatus(
          fake.assignCase(
            caseId: 'case-C-2026-0412',
            assigneeStaffId: 'a-user',
          ),
          422,
          'ADMIN_REPORT_ASSIGNEE_INVALID',
        );
      },
    );

    test('an unknown case is REPORT_CASE_NOT_FOUND (404)', () async {
      await expectStatus(
        fake.assignCase(caseId: 'nope', assigneeStaffId: null),
        404,
        'REPORT_CASE_NOT_FOUND',
      );
    });
  });
}
