import 'package:admin_api/admin_api.dart';

/// The seeded reports of the fake queue and the fake case data source: the
/// queue items, the staff they are assigned to and the deadlines the way the
/// server computes them, so both fakes agree on ids, kinds, categories,
/// assignees and deadlines (BRQ-13 R1, A2, AC1 to AC3).
abstract final class FakeReportSeed {
  static const _alertShare = 0.8;
  static const _legalDays = 20;

  /// The staff the seed assigns items to; the ids are the ones of the fake
  /// sign-in accounts, so "assigned to me" finds items for them.
  static const moderatorId = 'fake-staff-moderator';
  static const adminId = 'fake-staff-admin';
  static const moderator = AdminReportStaffRef(
    userId: moderatorId,
    displayName: 'Moderator',
    role: StaffRole.moderator,
  );
  static const admin = AdminReportStaffRef(
    userId: adminId,
    displayName: 'Admin',
    role: StaffRole.admin,
  );

  /// `due` plus the 80 % marker and the overdue flag, as the server sets
  /// them from the clock.
  static AdminReportDeadlines deadlinesFor(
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
    List<AdminReportReviewReason> reviewReasons = const [],
  }) {
    final createdAt = now.subtract(age);
    return AdminReportQueueItem(
      reviewReasons: reviewReasons,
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
      deadlines: deadlinesFor(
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

  /// The seeded items as they are at [now], before any assignment; the fake
  /// case data source builds the matching case details from them.
  static List<AdminReportQueueItem> seed(DateTime now) {
    // The latest Friday 10:00 UTC: an objection created then is due the
    // following Wednesday (3 working days, AC2).
    var friday = DateTime.utc(now.year, now.month, now.day, 10);
    while (friday.weekday != DateTime.friday || friday.isAfter(now)) {
      friday = friday.subtract(const Duration(days: 1));
    }
    const day = Duration(days: 1);
    final groupCreated = now.subtract(const Duration(days: 9));
    final fileCreated = now.subtract(const Duration(days: 4));
    final secondFileCreated = now.subtract(const Duration(days: 6));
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
        assignee: moderator,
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
        reviewReasons: const [],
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
        deadlines: deadlinesFor(
          now,
          createdAt: friday,
          legalDueAt: addWorkingDays(friday, 3),
          targetDueAt: addWorkingDays(friday, 2),
        ),
        assignee: admin,
      ),
      _case(
        now,
        number: 'C-2026-0445',
        reviewReasons: const [AdminReportReviewReason.pilot],
        kind: AdminReportCaseKind.eventReview,
        title: 'Board games night',
        target: AdminReportTargetType.event,
        age: const Duration(hours: 20),
        legalDueAt: now.subtract(const Duration(hours: 20)).add(day),
        targetIn: const Duration(hours: 2),
        assignee: moderator,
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
        assignee: admin,
      ),
      AdminReportQueueItem(
        reviewReasons: const [],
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
        deadlines: deadlinesFor(
          now,
          createdAt: groupCreated,
          legalDueAt: groupCreated.add(const Duration(days: _legalDays)),
          targetDueAt: groupCreated.add(const Duration(days: 5)),
        ),
        assignee: moderator,
      ),
      AdminReportQueueItem(
        reviewReasons: const [],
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
        deadlines: deadlinesFor(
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
          assignee: i % 3 == 0 ? moderator : null,
        ),
      // Event reviews of Story 202.6: always reviewed after 24 hours, flagged
      // after auto-approval, ambiguous match, and one that auto-approves
      // while a moderator reads it.
      _case(
        now,
        number: 'C-2026-0446',
        reviewReasons: const [AdminReportReviewReason.twoPerson],
        kind: AdminReportCaseKind.eventReview,
        title: 'Coffee for two',
        target: AdminReportTargetType.event,
        age: const Duration(hours: 30),
        legalDueAt: now.subtract(const Duration(hours: 30)).add(day),
        targetIn: const Duration(hours: 2),
      ),
      _case(
        now,
        number: 'C-2026-0447',
        reviewReasons: const [AdminReportReviewReason.pilot],
        kind: AdminReportCaseKind.eventReview,
        title: 'Sunday hike',
        target: AdminReportTargetType.event,
        age: const Duration(hours: 26),
        targetIn: const Duration(hours: 2),
      ),
      _case(
        now,
        number: 'C-2026-0448',
        reviewReasons: const [
          AdminReportReviewReason.genderRestricted,
          AdminReportReviewReason.stopWordAmbiguous,
        ],
        kind: AdminReportCaseKind.eventReview,
        title: 'Women-only yoga',
        target: AdminReportTargetType.event,
        age: const Duration(hours: 5),
        legalDueAt: now.subtract(const Duration(hours: 5)).add(day),
        targetIn: const Duration(hours: 2),
      ),
      _case(
        now,
        number: 'C-2026-0449',
        reviewReasons: const [AdminReportReviewReason.pilot],
        kind: AdminReportCaseKind.eventReview,
        title: 'Quiet reading club',
        target: AdminReportTargetType.event,
        age: const Duration(hours: 23),
        legalDueAt: now.subtract(const Duration(hours: 23)).add(day),
        targetIn: const Duration(hours: 2),
      ),
      // Appeals of Story 202.7: of a moderation decision (10 / 20 days), of
      // the signed-in moderator's own S1 decision filed an hour ago (the
      // 24-hour pause, A4) and of a case reply.
      _case(
        now,
        number: 'C-2026-0451',
        kind: AdminReportCaseKind.appeal,
        title: 'Aigerim',
        target: AdminReportTargetType.user,
        age: const Duration(days: 3),
        category: 'r6',
        severity: AdminReportSeverity.s2,
        status: AdminReportCaseStatus.appealed,
        targetIn: const Duration(days: 10),
        assignee: admin,
      ),
      _case(
        now,
        number: 'C-2026-0452',
        kind: AdminReportCaseKind.appeal,
        title: 'Rooftop picnic',
        target: AdminReportTargetType.event,
        age: const Duration(hours: 1),
        category: 'r1',
        severity: AdminReportSeverity.s1,
        status: AdminReportCaseStatus.appealed,
        targetIn: const Duration(days: 10),
      ),
      _case(
        now,
        number: 'C-2026-0453',
        kind: AdminReportCaseKind.appeal,
        title: 'Reply to a report',
        target: AdminReportTargetType.user,
        age: const Duration(days: 6),
        category: 'r3',
        severity: AdminReportSeverity.s3,
        status: AdminReportCaseStatus.appealed,
        targetIn: const Duration(days: 10),
      ),
      // The invitation file of Story 202.8 whose third report within 30 days
      // already applied the automatic cooldown (A25).
      AdminReportQueueItem(
        reviewReasons: const [],
        itemKind: AdminReportQueueItemKind.invitationFile,
        caseId: null,
        caseGroupId: 'file-2',
        caseNumber: null,
        caseKind: AdminReportCaseKind.report,
        title: 'Invitations of Dana',
        targetType: AdminReportTargetType.invitation,
        category: const AdminReportCategoryCode('r11'),
        severity: AdminReportSeverity.s3,
        status: AdminReportCaseStatus.received,
        reportsCount: 3,
        deadlines: deadlinesFor(
          now,
          createdAt: secondFileCreated,
          legalDueAt: secondFileCreated.add(const Duration(days: _legalDays)),
        ),
        assignee: null,
      ),
      // Story 202.9: two suspected minors suspended pending age
      // confirmation, one with the 7-day check still running and one whose
      // check expired without a decision (BRQ-13 A7).
      _case(
        now,
        number: 'C-2026-0490',
        kind: AdminReportCaseKind.report,
        title: 'Alikhan',
        target: AdminReportTargetType.user,
        age: const Duration(days: 3),
        category: 'r2',
        severity: AdminReportSeverity.s2,
        status: AdminReportCaseStatus.decided,
        targetIn: const Duration(days: 5),
      ),
      _case(
        now,
        number: 'C-2026-0491',
        kind: AdminReportCaseKind.report,
        title: 'Timur',
        target: AdminReportTargetType.user,
        age: const Duration(days: 10),
        category: 'r2',
        severity: AdminReportSeverity.s2,
        status: AdminReportCaseStatus.decided,
        targetIn: const Duration(days: 5),
      ),
    ];
  }
}
