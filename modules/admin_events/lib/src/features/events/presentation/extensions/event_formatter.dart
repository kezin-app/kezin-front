import 'package:admin_events/gen/l10n/admin_events_localizations.dart';
import 'package:intl/intl.dart';

/// Writes the server's dates in the interface language, in the local time
/// zone. Display only: no deadline is computed here (BRQ-13 R1).
class EventFormatter {
  const EventFormatter(this.l10n);

  final AdminEventsLocalizations l10n;

  /// A whole number grouped as the interface language writes it.
  String count(int value) =>
      NumberFormat.decimalPattern(l10n.localeName).format(value);

  String date(DateTime value) =>
      DateFormat.yMMMd(l10n.localeName).format(value.toLocal());

  String dateTime(DateTime value) =>
      DateFormat.yMMMd(l10n.localeName).add_Hm().format(value.toLocal());

  /// The date and time, or "Not set" when the server sent none.
  String dateTimeOrDash(DateTime? value) =>
      value == null ? l10n.eventsEmptyValue : dateTime(value);

  String range(DateTime start, DateTime end) {
    final from = start.toLocal();
    final to = end.toLocal();
    final sameDay =
        from.year == to.year && from.month == to.month && from.day == to.day;
    return sameDay
        ? l10n.eventRangeSameDay(
            DateFormat.yMMMd(l10n.localeName).format(from),
            DateFormat.Hm(l10n.localeName).format(from),
            DateFormat.Hm(l10n.localeName).format(to),
          )
        : '${dateTime(start)} - ${dateTime(end)}';
  }
}
