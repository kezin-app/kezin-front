import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/common/domain/entities/report_deadlines.dart';
import 'package:admin_moderation/src/common/presentation/extensions/report_time_formatter.dart';
import 'package:shared/ui_desktop.dart';

/// Writes the server's timestamps of a case for the case view: a local date
/// and time, a distance from [now] (when the case loaded) and the deadline
/// facts with the server's markers. Display only: no deadline is computed
/// here (BRQ-13 R1, A2; NFR-11).
class CaseFormatter {
  const CaseFormatter({required this.l10n, required this.now});

  final AdminModerationLocalizations l10n;
  final DateTime now;

  ReportTimeFormatter get _time => ReportTimeFormatter(l10n: l10n, now: now);

  /// A local date and time, for example "Dec 1, 2026, 10:00".
  String dateTime(DateTime value) => _time.dateTime(value);

  /// The calendar date the server sent as `yyyy-MM-dd`; text that is not a
  /// date is shown as it is.
  String day(String value) {
    final date = DateTime.tryParse(value);
    return date == null ? value : _time.date(date);
  }

  /// "in 3 days" or "2 hours overdue", counted from [now].
  String relativeOf(DateTime dueAt) => _time.relative(dueAt);

  /// A deadline as "relative, absolute"; an overdue or 80 % deadline names
  /// its state in words first.
  String deadline(
    DateTime dueAt, {
    bool overdue = false,
    bool alerted = false,
  }) {
    final value = l10n.caseDeadlineValue(relativeOf(dueAt), dateTime(dueAt));
    if (overdue) return l10n.caseDeadlineOverdue(value);
    if (alerted) return l10n.caseDeadlineAlerted(value);
    return value;
  }

  /// One deadline as the texts of a `KezinDeadlineBadge`.
  KezinQueueDeadline deadlineOf(DateTime dueAt, {bool overdue = false}) =>
      _time.deadline(dueAt, overdue: overdue);

  /// The legal deadline of [deadlines] with the server's markers.
  KezinQueueDeadline legalDeadline(ReportDeadlines deadlines) => _time.deadline(
    deadlines.legalDueAt,
    overdue: deadlines.isOverdue,
    alerted: deadlines.deadlineAlertedAt != null,
  );
}
