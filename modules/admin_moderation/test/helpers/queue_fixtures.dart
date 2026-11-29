import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/domain/entities/report_deadlines.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/common/domain/entities/report_staff_ref.dart';
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item_kind.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_page.dart';

/// A Friday, 10:00 UTC: the "now" of the fixtures.
final DateTime fixtureNow = DateTime.utc(2026, 11, 27, 10);

QueueItem queueItem(
  String id, {
  QueueItemKind itemKind = QueueItemKind.singleCase,
  ReportCaseKind caseKind = ReportCaseKind.report,
  Duration legalIn = const Duration(days: 4),
  bool overdue = false,
  bool alerted = false,
  Duration? targetIn,
  ReportSeverity? severity = ReportSeverity.s2,
  String? category = 'r3',
  ReportStaffRef? assignee,
  int reportsCount = 1,
}) {
  final grouped = itemKind != QueueItemKind.singleCase;
  return QueueItem(
    itemKind: itemKind,
    caseId: grouped ? null : 'case-$id',
    caseGroupId: grouped ? 'group-$id' : null,
    caseNumber: grouped ? null : 'C-$id',
    caseKind: caseKind,
    title: 'Title $id',
    targetType: ReportTargetType.event,
    categoryCode: category,
    severity: severity,
    status: ReportCaseStatus.received,
    reportsCount: reportsCount,
    assignee: assignee,
    deadlines: ReportDeadlines(
      createdAt: fixtureNow.subtract(const Duration(days: 10)),
      legalDueAt: fixtureNow.add(legalIn),
      targetDueAt: targetIn == null ? null : fixtureNow.add(targetIn),
      deadlineAlertedAt: alerted || overdue
          ? fixtureNow.subtract(const Duration(days: 1))
          : null,
      overdueAt: overdue ? fixtureNow.add(legalIn) : null,
      isOverdue: overdue,
    ),
  );
}

QueuePage queuePage(
  List<QueueItem> items, {
  int page = 1,
  int totalPages = 1,
  int? totalItems,
  bool canRegister = false,
}) => QueuePage(
  items: items,
  page: page,
  totalPages: totalPages,
  totalItems: totalItems ?? items.length,
  canRegister: canRegister,
);
