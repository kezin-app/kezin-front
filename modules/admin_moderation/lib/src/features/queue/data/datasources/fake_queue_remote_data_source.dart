import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/common/data/fakes/fake_admin_api_error.dart';
import 'package:admin_moderation/src/features/queue/data/datasources/queue_remote_data_source.dart';
import 'package:admin_moderation/src/features/queue/data/models/queue_remote_request.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// A seeded stand-in for `admin_reports_list_queue` until the reports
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
@Singleton(as: QueueRemoteDataSource)
class FakeQueueRemoteDataSource implements QueueRemoteDataSource {
  FakeQueueRemoteDataSource()
    : this.withClock(DateTime.now, delay: const Duration(milliseconds: 300));

  @visibleForTesting
  FakeQueueRemoteDataSource.withClock(
    this._now, {
    this.delay = Duration.zero,
  });

  final DateTime Function() _now;
  final Duration delay;

  static const _path = '/v1/admin/reports/queue';
  static const _alertShare = 0.8;
  static const _legalDays = 20;

  /// The staff the seed assigns items to; the ids are the ones of the fake
  /// sign-in accounts, so "assigned to me" finds items for them.
  static const moderatorId = 'fake-staff-moderator';
  static const adminId = 'fake-staff-admin';
  static const _moderator = AdminReportStaffRef(
    userId: moderatorId,
    displayName: 'Moderator',
    role: StaffRole.moderator,
  );
  static const _admin = AdminReportStaffRef(
    userId: adminId,
    displayName: 'Admin',
    role: StaffRole.admin,
  );

  @override
  Future<AdminReportQueueItemPageResponse> listQueue(
    QueueRemoteRequest request,
  ) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    const keys = {'legal_due_at', 'target_due_at', 'created_at', 'severity'};
    if (!keys.contains(request.sortKey)) {
      throw fakeAdminApiError(
        path: _path,
        method: 'GET',
        statusCode: 422,
        errorCode: 'INVALID_SORT_KEY',
      );
    }
    final now = _now().toUtc();
    final items = _seed(now).where((item) => _matches(item, request)).toList()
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

  /// `due` plus the 80 % marker and the overdue flag, as the server sets
  /// them from the clock.
  static AdminReportDeadlines _deadlines(
    DateTime now, {
    required DateTime createdAt,
    required DateTime legalDueAt,
    DateTime? targetDueAt,
    DateTime? triageDueAt,
  }) {
    final total = legalDueAt.difference(createdAt);
    final alertAt = createdAt.add(
      Duration(microseconds: (total.inMicroseconds * _alertShare).round()),
    );
    final overdue = now.isAfter(legalDueAt);
    return AdminReportDeadlines(
      createdAt: createdAt,
      legalDueAt: legalDueAt,
      targetDueAt: targetDueAt,
      triageDueAt: triageDueAt,
      deadlineAlertedAt: now.isAfter(alertAt) ? alertAt : null,
      overdueAt: overdue ? legalDueAt : null,
      isOverdue: overdue,
    );
  }

  /// [days] working days after [from] (Monday to Friday; the official
  /// holiday calendar is the server's business).
  static DateTime addWorkingDays(DateTime from, int days) {
    var date = from;
    var left = days;
    while (left > 0) {
      date = date.add(const Duration(days: 1));
      if (date.weekday != DateTime.saturday &&
          date.weekday != DateTime.sunday) {
        left--;
      }
    }
    return date;
  }

  static AdminReportQueueItem _case(
    DateTime now, {
    required String number,
    required AdminReportCaseKind kind,
    required String title,
    required AdminReportTargetType target,
    required Duration age,
    String? category,
    AdminReportSeverity? severity,
    AdminReportCaseStatus status = AdminReportCaseStatus.received,
    AdminReportStaffRef? assignee,
    DateTime? legalDueAt,
    Duration? targetIn,
    Duration? triageIn,
  }) {
    final createdAt = now.subtract(age);
    return AdminReportQueueItem(
      itemKind: AdminReportQueueItemKind.case2,
      caseId: 'case-$number',
      caseGroupId: null,
      caseNumber: number,
      caseKind: kind,
      title: title,
      targetType: target,
      category: category == null ? null : AdminReportCategoryCode(category),
      severity: severity,
      status: status,
      reportsCount: 1,
      deadlines: _deadlines(
        now,
        createdAt: createdAt,
        legalDueAt:
            legalDueAt ?? createdAt.add(const Duration(days: _legalDays)),
        targetDueAt: targetIn == null ? null : createdAt.add(targetIn),
        triageDueAt: triageIn == null ? null : createdAt.add(triageIn),
      ),
      assignee: assignee,
    );
  }

  static List<AdminReportQueueItem> _seed(DateTime now) {
    // The latest Friday 10:00 UTC: an objection created then is due the
    // following Wednesday (3 working days, AC2).
    var friday = DateTime.utc(now.year, now.month, now.day, 10);
    while (friday.weekday != DateTime.friday || friday.isAfter(now)) {
      friday = friday.subtract(const Duration(days: 1));
    }
    const day = Duration(days: 1);
    final groupCreated = now.subtract(const Duration(days: 9));
    final fileCreated = now.subtract(const Duration(days: 4));
    return [
      _case(
        now,
        number: 'C-2026-0412',
        kind: AdminReportCaseKind.report,
        title: 'Sunset yoga',
        target: AdminReportTargetType.event,
        age: const Duration(days: 23),
        category: 'r1',
        severity: AdminReportSeverity.s1,
        triageIn: const Duration(hours: 4),
      ),
      _case(
        now,
        number: 'C-2026-0431',
        kind: AdminReportCaseKind.report,
        title: 'Aigerim',
        target: AdminReportTargetType.user,
        age: const Duration(days: 17),
        category: 'r6',
        severity: AdminReportSeverity.s2,
        status: AdminReportCaseStatus.triaged,
        assignee: _moderator,
        targetIn: const Duration(days: 5),
      ),
      _case(
        now,
        number: 'C-2026-0440',
        kind: AdminReportCaseKind.guestComplaint,
        title: 'Platform',
        target: AdminReportTargetType.platform,
        age: Duration.zero,
        category: 'r16',
      ),
      AdminReportQueueItem(
        itemKind: AdminReportQueueItemKind.case2,
        caseId: 'case-C-2026-0441',
        caseGroupId: null,
        caseNumber: 'C-2026-0441',
        caseKind: AdminReportCaseKind.appeal,
        title: 'Objection to an automated decision',
        targetType: AdminReportTargetType.user,
        category: const AdminReportCategoryCode('r15'),
        severity: AdminReportSeverity.s3,
        status: AdminReportCaseStatus.appealed,
        reportsCount: 1,
        deadlines: _deadlines(
          now,
          createdAt: friday,
          legalDueAt: addWorkingDays(friday, 3),
          targetDueAt: addWorkingDays(friday, 2),
        ),
        assignee: _admin,
      ),
      _case(
        now,
        number: 'C-2026-0445',
        kind: AdminReportCaseKind.eventReview,
        title: 'Board games night',
        target: AdminReportTargetType.event,
        age: const Duration(hours: 20),
        legalDueAt: now.subtract(const Duration(hours: 20)).add(day),
        targetIn: const Duration(hours: 2),
        assignee: _moderator,
      ),
      _case(
        now,
        number: 'C-2026-0450',
        kind: AdminReportCaseKind.staffReport,
        title: 'Dias',
        target: AdminReportTargetType.avatar,
        age: const Duration(days: 2),
        category: 'r13',
        severity: AdminReportSeverity.s2,
        assignee: _admin,
      ),
      AdminReportQueueItem(
        itemKind: AdminReportQueueItemKind.caseGroup,
        caseId: null,
        caseGroupId: 'group-1',
        caseNumber: null,
        caseKind: AdminReportCaseKind.report,
        title: 'Rooftop picnic',
        targetType: AdminReportTargetType.event,
        category: const AdminReportCategoryCode('r5'),
        severity: AdminReportSeverity.s2,
        status: AdminReportCaseStatus.triaged,
        reportsCount: 4,
        deadlines: _deadlines(
          now,
          createdAt: groupCreated,
          legalDueAt: groupCreated.add(const Duration(days: _legalDays)),
          targetDueAt: groupCreated.add(const Duration(days: 5)),
        ),
        assignee: _moderator,
      ),
      AdminReportQueueItem(
        itemKind: AdminReportQueueItemKind.invitationFile,
        caseId: null,
        caseGroupId: 'file-1',
        caseNumber: null,
        caseKind: AdminReportCaseKind.report,
        title: 'Invitations of Marat',
        targetType: AdminReportTargetType.invitation,
        category: const AdminReportCategoryCode('r11'),
        severity: AdminReportSeverity.s3,
        status: AdminReportCaseStatus.received,
        reportsCount: 7,
        deadlines: _deadlines(
          now,
          createdAt: fileCreated,
          legalDueAt: fileCreated.add(const Duration(days: _legalDays)),
        ),
        assignee: null,
      ),
      for (var i = 0; i < 20; i++)
        _case(
          now,
          number: 'C-2026-${500 + i}',
          kind: AdminReportCaseKind.report,
          title: 'Meetup ${i + 1}',
          target: AdminReportTargetType.event,
          age: Duration(days: i % 14, hours: i),
          category: 'r${i % 17 + 1}',
          severity: AdminReportSeverity.values[i % 4],
          status: i.isEven
              ? AdminReportCaseStatus.received
              : AdminReportCaseStatus.triaged,
          assignee: i % 3 == 0 ? _moderator : null,
        ),
    ];
  }
}
