import 'package:admin_moderation/src/features/queue/domain/entities/queue_case_kind.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_case_status.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_deadlines.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item_kind.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_page.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_severity.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_staff_ref.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_target_type.dart';

/// A Friday, 10:00 UTC: the "now" of the fixtures.
final DateTime fixtureNow = DateTime.utc(2026, 11, 27, 10);

QueueItem queueItem(
  String id, {
  QueueItemKind itemKind = QueueItemKind.singleCase,
  QueueCaseKind caseKind = QueueCaseKind.report,
  Duration legalIn = const Duration(days: 4),
  bool overdue = false,
  bool alerted = false,
  Duration? targetIn,
  QueueSeverity? severity = QueueSeverity.s2,
  String? category = 'r3',
  QueueStaffRef? assignee,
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
    targetType: QueueTargetType.event,
    categoryCode: category,
    severity: severity,
    status: QueueCaseStatus.received,
    reportsCount: reportsCount,
    assignee: assignee,
    deadlines: QueueDeadlines(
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
}) => QueuePage(
  items: items,
  page: page,
  totalPages: totalPages,
  totalItems: totalItems ?? items.length,
);
