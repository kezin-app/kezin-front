import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/common/domain/entities/event_review_reason.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/presentation/extensions/event_review_reason_labels_x.dart';
import 'package:admin_moderation/src/common/presentation/extensions/report_labels_x.dart';
import 'package:admin_moderation/src/common/presentation/extensions/report_time_formatter.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item.dart';
import 'package:admin_moderation/src/features/queue/presentation/extensions/queue_labels_x.dart';
import 'package:shared/ui_desktop.dart';

/// Turns queue items into the texts of `KezinQueueRow`s. Deadlines come
/// from the server: this only writes them as a local date and time and as
/// a distance from [now] (when the page loaded), and picks the markers from
/// the server's flags `is_overdue` and `deadline_alerted_at`. It computes
/// no deadline (BRQ-13 R1, A2; NFR-11).
class QueueRowMapper {
  const QueueRowMapper({required this.l10n, required this.now});

  final AdminModerationLocalizations l10n;
  final DateTime now;

  List<KezinQueueRow> rows(List<QueueItem> items) => [
    for (final item in items) row(item),
  ];

  KezinQueueRow row(QueueItem item) {
    final deadlines = item.deadlines;
    final category = item.categoryCode;
    final severity = item.severity;
    final nearTerm = deadlines.nearTermDueAt;
    return KezinQueueRow(
      id: item.id,
      itemKindLabel: item.itemKind.label(l10n),
      caseNumberLabel: item.caseNumber ?? l10n.queueNoCaseNumber,
      caseKindLabel: item.caseKind.label(l10n),
      targetTypeLabel: item.targetType.label(l10n),
      title: item.title,
      // An event under review carries no category: why it is in review
      // takes that line (BRQ-13 R1, R3).
      categoryLabel: item.caseKind == ReportCaseKind.eventReview
          ? _reasonsLabel(item.reviewReasons)
          : category == null
          ? l10n.queueNoCategory
          : reportCategoryLabel(l10n, category),
      severityLabel: severity == null
          ? l10n.queueNoSeverity
          : severity.name.toUpperCase(),
      severitySemanticLabel: severity?.spoken(l10n),
      statusLabel: item.status.label(l10n),
      reportsLabel: item.reportsCount > 1
          ? l10n.queueReportsCount(item.reportsCount)
          : null,
      assigneeLabel: item.assignee?.displayName ?? l10n.queueUnassigned,
      isOverdue: deadlines.isOverdue,
      legalDeadline: deadline(
        deadlines.legalDueAt,
        overdue: deadlines.isOverdue,
        alerted: deadlines.deadlineAlertedAt != null,
      ),
      targetDeadline: nearTerm == null ? null : deadline(nearTerm),
    );
  }

  String? _reasonsLabel(List<EventReviewReason> reasons) => reasons.isEmpty
      ? null
      : reasons.map((reason) => reason.label(l10n)).join(', ');

  KezinQueueDeadline deadline(
    DateTime dueAt, {
    bool overdue = false,
    bool alerted = false,
  }) => _time.deadline(dueAt, overdue: overdue, alerted: alerted);

  /// "in 3 days" before [dueAt], "2 hours overdue" after it.
  String relative(DateTime dueAt) => _time.relative(dueAt);

  ReportTimeFormatter get _time => ReportTimeFormatter(l10n: l10n, now: now);
}
