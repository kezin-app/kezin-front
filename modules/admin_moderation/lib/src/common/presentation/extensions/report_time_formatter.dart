import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:intl/intl.dart';
import 'package:shared/ui_desktop.dart';

/// Writes the server's timestamps of a report in the interface language: a
/// local date and time, and a distance from [now] (when the page loaded).
/// Display only: nothing here computes a deadline, and the markers come from
/// the server's flags `is_overdue` and `deadline_alerted_at` (BRQ-13 R1, A2;
/// NFR-11).
class ReportTimeFormatter {
  const ReportTimeFormatter({required this.l10n, required this.now});

  final AdminModerationLocalizations l10n;
  final DateTime now;

  /// A local date and time, for example "Dec 1, 2026, 10:00".
  String dateTime(DateTime value) =>
      DateFormat.yMMMd(l10n.localeName).add_Hm().format(value.toLocal());

  /// A date without a time, for example "Dec 1, 2026".
  String date(DateTime value) =>
      DateFormat.yMMMd(l10n.localeName).format(value);

  /// The deadline of a case that is over: its date, with no countdown and no
  /// marker. "Was due" only once the date has passed.
  KezinQueueDeadline pastDeadline(DateTime dueAt) => KezinQueueDeadline(
    relativeLabel: dueAt.isAfter(now)
        ? l10n.caseDeadlineClosed
        : l10n.caseDeadlineWasDue,
    absoluteLabel: dateTime(dueAt),
  );

  /// One deadline as the texts of a `KezinDeadlineBadge`: [overdue] and
  /// [alerted] are the server's flags and pick the marker.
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
      absoluteLabel: dateTime(dueAt),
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
