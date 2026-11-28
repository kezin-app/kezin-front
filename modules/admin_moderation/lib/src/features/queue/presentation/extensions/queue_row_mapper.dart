import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item.dart';
import 'package:admin_moderation/src/features/queue/presentation/extensions/queue_labels_x.dart';
import 'package:intl/intl.dart';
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
      categoryLabel: category == null
          ? l10n.queueNoCategory
          : queueCategoryLabel(l10n, category),
      severityLabel: severity == null
          ? l10n.queueNoSeverity
          : severity.name.toUpperCase(),
      statusLabel: item.status.label(l10n),
      reportsCount: item.reportsCount,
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

  KezinQueueDeadline deadline(
    DateTime dueAt, {
    bool overdue = false,
    bool alerted = false,
  }) {
    final tone = overdue
        ? KezinDeadlineTone.overdue
        : alerted
        ? KezinDeadlineTone.alerted
        : KezinDeadlineTone.normal;
    return KezinQueueDeadline(
      relativeLabel: relative(dueAt),
      absoluteLabel: DateFormat.yMMMd(
        l10n.localeName,
      ).add_Hm().format(dueAt.toLocal()),
      tone: tone,
      markerLabel: switch (tone) {
        KezinDeadlineTone.overdue => l10n.queueDeadlineOverdue,
        KezinDeadlineTone.alerted => l10n.queueDeadlineAlerted,
        KezinDeadlineTone.normal => null,
      },
    );
  }

  /// "in 3 days" before [dueAt], "2 hours overdue" after it; the largest
  /// whole unit among days, hours and minutes (at least one minute).
  String relative(DateTime dueAt) {
    final diff = dueAt.difference(now);
    final late = diff.isNegative;
    final span = late ? -diff : diff;
    if (span.inDays >= 1) {
      return late
          ? l10n.queueOverdueDays(span.inDays)
          : l10n.queueDueInDays(span.inDays);
    }
    if (span.inHours >= 1) {
      return late
          ? l10n.queueOverdueHours(span.inHours)
          : l10n.queueDueInHours(span.inHours);
    }
    final minutes = span.inMinutes < 1 ? 1 : span.inMinutes;
    return late
        ? l10n.queueOverdueMinutes(minutes)
        : l10n.queueDueInMinutes(minutes);
  }
}
