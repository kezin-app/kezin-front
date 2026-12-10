import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/queue/data/models/queue_remote_request.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_report_seed.dart';
import 'package:admin_test_support/src/admin_moderation/features/queue/data/datasources/fake_queue_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

QueueRemoteRequest _request({
  int page = 1,
  String sortKey = 'legal_due_at',
  AdminUsersListAccountDeletionsSortingMethod method =
      AdminUsersListAccountDeletionsSortingMethod.asc,
  AdminReportQueueItemKind? itemKind,
  List<AdminReportCaseKind>? caseKind,
  List<AdminReportSeverity>? severity,
  String? assignee,
  bool? unassigned,
  bool? overdueOnly,
}) => QueueRemoteRequest(
  pageNumber: page,
  limit: 20,
  sortKey: sortKey,
  sortingMethod: method,
  itemKind: itemKind,
  caseKind: caseKind,
  severity: severity,
  assigneeStaffId: assignee,
  unassigned: unassigned,
  overdueOnly: overdueOnly,
);

void main() {
  // A Friday.
  final now = DateTime.utc(2026, 11, 27, 12);
  late FakeQueueRemoteDataSource fake;

  setUp(() => fake = FakeQueueRemoteDataSource.withClock(() => now));

  test('lists the seed sorted by the legal deadline, overdue first', () async {
    final page = await fake.listQueue(_request());
    final due = [for (final i in page.items) i.deadlines.legalDueAt];
    expect(due, [...due]..sort());
    expect(page.items.first.deadlines.isOverdue, isTrue);
    expect(
      page.items.takeWhile((i) => i.deadlines.isOverdue),
      isNotEmpty,
    );
    // Once a deadline is not overdue, no later one is.
    final firstOnTime = page.items.indexWhere((i) => !i.deadlines.isOverdue);
    expect(
      page.items.skip(firstOnTime).any((i) => i.deadlines.isOverdue),
      isFalse,
    );
  });

  test('pages the queue in twenties', () async {
    final first = await fake.listQueue(_request());
    final second = await fake.listQueue(_request(page: 2));
    expect(first.items, hasLength(20));
    expect(first.pagination.hasNext, isTrue);
    expect(second.pagination.page, 2);
    expect(second.pagination.hasPrevious, isTrue);
    expect(
      first.pagination.totalItems,
      first.items.length + second.items.length,
    );
  });

  test('serves every item kind and every case kind', () async {
    final all = [
      ...(await fake.listQueue(_request())).items,
      ...(await fake.listQueue(_request(page: 2))).items,
    ];
    expect(
      all.map((i) => i.itemKind).toSet(),
      AdminReportQueueItemKind.values.toSet(),
    );
    expect(
      all.map((i) => i.caseKind).toSet(),
      AdminReportCaseKind.values.toSet(),
    );
  });

  test('a case group and a file carry case_group_id, a case its id', () async {
    final groups = await fake.listQueue(
      _request(itemKind: AdminReportQueueItemKind.caseGroup),
    );
    expect(groups.items, isNotEmpty);
    for (final item in groups.items) {
      expect(item.caseGroupId, isNotNull);
      expect(item.caseId, isNull);
      expect(item.reportsCount, greaterThan(1));
    }
    final cases = await fake.listQueue(
      _request(itemKind: AdminReportQueueItemKind.case2),
    );
    expect(cases.items.every((i) => i.caseId != null), isTrue);
  });

  test('a complaint created now is due 20 calendar days later', () async {
    final page = await fake.listQueue(
      _request(caseKind: [AdminReportCaseKind.guestComplaint]),
    );
    final complaint = page.items.single;
    expect(complaint.deadlines.createdAt, now);
    expect(
      complaint.deadlines.legalDueAt,
      complaint.deadlines.createdAt.add(const Duration(days: 20)),
    );
    expect(complaint.deadlines.isOverdue, isFalse);
  });

  test('an objection created on a Friday is due the following Wednesday', () {
    expect(
      FakeReportSeed.addWorkingDays(
        DateTime.utc(2026, 11, 27),
        3,
      ).weekday,
      DateTime.wednesday,
    );
    expect(
      FakeReportSeed.addWorkingDays(DateTime.utc(2026, 11, 27), 3),
      DateTime.utc(2026, 12, 2),
    );
  });

  test('the objection of the seed is due on a Wednesday', () async {
    final page = await fake.listQueue(
      _request(caseKind: [AdminReportCaseKind.appeal]),
    );
    expect(
      page.items.map((item) => item.caseNumber),
      unorderedEquals([
        'C-2026-0441',
        'C-2026-0451',
        'C-2026-0452',
        'C-2026-0453',
      ]),
    );
    final objection = page.items.firstWhere(
      (item) => item.caseNumber == 'C-2026-0441',
    );
    expect(objection.deadlines.createdAt.weekday, DateTime.friday);
    expect(objection.deadlines.legalDueAt.weekday, DateTime.wednesday);
  });

  test(
    'overdue items are flagged and alerted, 80 % ones are alerted only',
    () async {
      final page = await fake.listQueue(_request());
      for (final item in page.items) {
        final d = item.deadlines;
        if (d.isOverdue) {
          expect(d.deadlineAlertedAt, isNotNull);
          expect(d.overdueAt, d.legalDueAt);
        }
        if (d.deadlineAlertedAt != null && !d.isOverdue) {
          final total = d.legalDueAt.difference(d.createdAt);
          expect(
            (d.deadlineAlertedAt ?? d.createdAt)
                    .difference(d.createdAt)
                    .inMicroseconds /
                total.inMicroseconds,
            closeTo(0.8, 0.001),
          );
        }
      }
      expect(
        page.items.any(
          (i) =>
              i.deadlines.deadlineAlertedAt != null && !i.deadlines.isOverdue,
        ),
        isTrue,
      );
    },
  );

  test('filters by overdue only, severity, assignee and unassigned', () async {
    final overdue = await fake.listQueue(_request(overdueOnly: true));
    expect(overdue.items, isNotEmpty);
    expect(overdue.items.every((i) => i.deadlines.isOverdue), isTrue);

    final s1 = await fake.listQueue(
      _request(severity: [AdminReportSeverity.s1]),
    );
    expect(s1.items.every((i) => i.severity == AdminReportSeverity.s1), isTrue);

    final mine = await fake.listQueue(
      _request(assignee: FakeReportSeed.moderatorId),
    );
    expect(mine.items, isNotEmpty);
    expect(
      mine.items.every(
        (i) => i.assignee?.userId == FakeReportSeed.moderatorId,
      ),
      isTrue,
    );

    final nobody = await fake.listQueue(_request(unassigned: true));
    expect(nobody.items.every((i) => i.assignee == null), isTrue);
  });

  test('sorts descending on request', () async {
    final page = await fake.listQueue(
      _request(
        method: AdminUsersListAccountDeletionsSortingMethod.desc,
      ),
    );
    final due = [for (final i in page.items) i.deadlines.legalDueAt];
    expect(due, [...due]..sort((a, b) => b.compareTo(a)));
  });

  test('an unknown sort key is INVALID_SORT_KEY (422)', () async {
    await expectLater(
      fake.listQueue(_request(sortKey: 'nope')),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          422,
        ),
      ),
    );
  });
}
