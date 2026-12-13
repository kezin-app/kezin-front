// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/queue/data/datasources/queue_remote_data_source.dart';
import 'package:admin_moderation/src/features/queue/data/models/queue_remote_request.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_appeals.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_assignments.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_replies.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_triage.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_event_reviews.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_registered_cases.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_report_seed.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:flutter/foundation.dart';

/// A seeded test double for `admin_reports_list_queue` until the reports
/// backend exists. It plays the server: it filters, sorts (`legal_due_at`,
/// `target_due_at`, `created_at`, `severity`; any other key is
/// `INVALID_SORT_KEY`) and pages the seed, and it computes the deadlines the
/// way the server will (legal deadline = created + 20 calendar days; for an
/// objection created on a Friday, 3 working days, the following Wednesday;
/// `is_overdue` and the 80 % marker from the clock), so the screen shows the
/// server's values and computes none (BRQ-13 R1, A2, AC1 to AC3).
///
/// The seed holds single cases of every kind, an objection, a case group
/// (`case_group_id`, D-36), an invitation file, overdue and 80 % items, and
/// 20 more reports so the queue has two pages. Every staff role is let in.
class FakeQueueRemoteDataSource implements QueueRemoteDataSource {
  FakeQueueRemoteDataSource(
    FakeCaseAssignments assignments,
    FakeCaseTriage triage,
    FakeCaseReplies replies,
    FakeEventReviews eventReviews,
    FakeAppeals appeals,
    FakeRegisteredCases registered,
  ) : this.withClock(
        DateTime.now,
        delay: const Duration(milliseconds: 300),
        assignments: assignments,
        triage: triage,
        replies: replies,
        eventReviews: eventReviews,
        appeals: appeals,
        registered: registered,
      );

  @visibleForTesting
  FakeQueueRemoteDataSource.withClock(
    this._now, {
    this.delay = Duration.zero,
    FakeCaseAssignments? assignments,
    FakeCaseTriage? triage,
    FakeCaseReplies? replies,
    FakeEventReviews? eventReviews,
    FakeAppeals? appeals,
    FakeRegisteredCases? registered,
  }) : _assignments = assignments ?? FakeCaseAssignments(),
       _triage = triage ?? FakeCaseTriage(),
       _replies = replies ?? FakeCaseReplies(),
       _eventReviews = eventReviews ?? FakeEventReviews(),
       _appeals = appeals ?? FakeAppeals(),
       _registered = registered ?? FakeRegisteredCases();

  final DateTime Function() _now;
  final Duration delay;
  final FakeCaseAssignments _assignments;
  final FakeCaseTriage _triage;
  final FakeCaseReplies _replies;
  final FakeEventReviews _eventReviews;
  final FakeAppeals _appeals;
  final FakeRegisteredCases _registered;

  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const listOp = 'moderation_queue.list';

  static const _path = '/v1/admin/reports/queue';
  @override
  Future<AdminReportQueueItemPageResponse> listQueue(
    QueueRemoteRequest request,
  ) async {
    await FakeCallControl.instance.enter(listOp);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    const keys = {'legal_due_at', 'target_due_at', 'created_at', 'severity'};
    if (!keys.contains(request.sortKey)) {
      throw fakeAdminApiError(
        path: _path,
        statusCode: 422,
        errorCode: 'INVALID_SORT_KEY',
      );
    }
    final now = _now().toUtc();
    final items =
        [
            for (final item in [
              ...FakeReportSeed.seed(now),
              for (final registered in _registered.all) registered.item,
            ])
              if (!_answered(item)) _changed(item),
          ].where((item) => _matches(item, request)).toList()
          ..sort((a, b) => _compare(a, b, request));

    final limit = request.limit < 1 ? 20 : request.limit;
    final totalPages = items.isEmpty ? 1 : (items.length / limit).ceil();
    final page = request.pageNumber.clamp(1, totalPages);
    final start = (page - 1) * limit;
    final end = (start + limit).clamp(0, items.length);
    return AdminReportQueueItemPageResponse(
      items: items.sublist(start, end),
      pagination: PaginationMeta(
        page: page,
        limit: limit,
        totalItems: items.length,
        totalPages: totalPages,
        hasNext: page < totalPages,
        hasPrevious: page > 1,
      ),
    );
  }

  /// Whether the item is no longer open: its case got a reply or, for an
  /// event review, a decision, or every
  /// member case of its group did (the queue lists open cases only). The
  /// member ids are the ones `FakeCaseRemoteDataSource` gives them.
  bool _answered(AdminReportQueueItem item) {
    final caseId = item.caseId;
    if (caseId != null) {
      return _replies.of(caseId) != null ||
          _appeals.of(caseId) != null ||
          _eventReviews.isDecided(FakeEventReviews.eventIdOf(caseId));
    }
    final groupId = item.caseGroupId;
    if (groupId == null) return false;
    return item.reportsCount > 0 &&
        [
          for (var i = 0; i < item.reportsCount; i++) 'case-$groupId-${i + 1}',
        ].every((id) => _replies.of(id) != null);
  }

  /// The seeded item with what staff changed since the app started: the
  /// assignee and the triage (severity, status, target deadline).
  AdminReportQueueItem _changed(AdminReportQueueItem item) {
    final id = item.caseId ?? item.caseGroupId;
    if (id == null) return item;
    final assigned = _assignments.isChanged(id);
    final caseId = item.caseId;
    final triage = caseId == null ? null : _triage.of(caseId);
    if (!assigned && triage == null) return item;
    final deadlines = item.deadlines;
    return AdminReportQueueItem(
      reviewReasons: item.reviewReasons,
      itemKind: item.itemKind,
      caseId: item.caseId,
      caseGroupId: item.caseGroupId,
      caseNumber: item.caseNumber,
      caseKind: item.caseKind,
      title: item.title,
      targetType: item.targetType,
      category: item.category,
      severity: triage?.severity ?? item.severity,
      status: triage?.status ?? item.status,
      reportsCount: item.reportsCount,
      deadlines: triage == null
          ? deadlines
          : AdminReportDeadlines(
              createdAt: deadlines.createdAt,
              legalDueAt: deadlines.legalDueAt,
              targetDueAt: triage.targetDueAt,
              triageDueAt: null,
              deadlineAlertedAt: deadlines.deadlineAlertedAt,
              overdueAt: deadlines.overdueAt,
              isOverdue: deadlines.isOverdue,
            ),
      assignee: assigned ? _assignments.assigneeOf(id) : item.assignee,
    );
  }

  static bool _matches(AdminReportQueueItem item, QueueRemoteRequest r) {
    if (r.itemKind != null && item.itemKind != r.itemKind) return false;
    final caseKind = r.caseKind;
    if (caseKind != null && !caseKind.contains(item.caseKind)) return false;
    final severity = r.severity;
    if (severity != null && !severity.contains(item.severity)) return false;
    final status = r.status;
    if (status != null && !status.contains(item.status)) return false;
    final assignee = r.assigneeStaffId;
    if (assignee != null && item.assignee?.userId != assignee) return false;
    if (r.unassigned ?? false) {
      if (item.assignee != null) return false;
    }
    if ((r.overdueOnly ?? false) && !item.deadlines.isOverdue) return false;
    return true;
  }

  static int _compare(
    AdminReportQueueItem a,
    AdminReportQueueItem b,
    QueueRemoteRequest r,
  ) {
    final result = switch (r.sortKey) {
      'legal_due_at' => a.deadlines.legalDueAt.compareTo(
        b.deadlines.legalDueAt,
      ),
      'target_due_at' => _nullsLast(
        a.deadlines.targetDueAt,
        b.deadlines.targetDueAt,
      ),
      'severity' => _severityRank(a).compareTo(_severityRank(b)),
      _ => a.deadlines.createdAt.compareTo(b.deadlines.createdAt),
    };
    final ordered =
        r.sortingMethod == AdminUsersListAccountDeletionsSortingMethod.desc
        ? -result
        : result;
    return ordered != 0
        ? ordered
        : a.deadlines.createdAt.compareTo(b.deadlines.createdAt);
  }

  static int _nullsLast(DateTime? a, DateTime? b) {
    if (a == null && b == null) return 0;
    if (a == null) return 1;
    if (b == null) return -1;
    return a.compareTo(b);
  }

  static int _severityRank(AdminReportQueueItem item) =>
      item.severity?.index ?? AdminReportSeverity.values.length;
}
