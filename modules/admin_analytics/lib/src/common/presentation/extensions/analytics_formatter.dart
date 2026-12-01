import 'package:admin_analytics/gen/l10n/admin_analytics_localizations.dart';
import 'package:intl/intl.dart';

/// Writes what the server sends in the interface language. Display only:
/// every figure and date is the server's, nothing is counted here.
class AnalyticsFormatter {
  const AnalyticsFormatter(this.l10n);

  final AdminAnalyticsLocalizations l10n;

  String get _locale => l10n.localeName;

  /// A calendar date or an instant, written as a date.
  String date(DateTime value) => DateFormat.yMMMd(_locale).format(value);

  /// A calendar date sent as `YYYY-MM-DD`.
  String dateString(String value) {
    final parsed = DateTime.tryParse(value);
    return parsed == null ? value : date(parsed);
  }

  /// An instant in the local time zone.
  String dateTime(DateTime value) =>
      DateFormat.yMMMd(_locale).add_Hm().format(value.toLocal());

  /// A day with its weekday, for the daily lists.
  String day(String value) {
    final parsed = DateTime.tryParse(value);
    return parsed == null ? value : DateFormat.yMMMEd(_locale).format(parsed);
  }

  String month(String value) {
    final parsed = DateTime.tryParse('$value-01');
    return parsed == null ? value : DateFormat.yMMMM(_locale).format(parsed);
  }

  /// A count with the digit grouping of the language (80 000).
  String count(num value) => NumberFormat.decimalPattern(_locale).format(value);

  /// An average with at most one decimal.
  String average(num value) => NumberFormat('#,##0.#', _locale).format(value);

  /// A percent the server sent, or "n/a" for null (BRQ-13 A23).
  String percent(int? value) =>
      value == null ? l10n.analyticsNotAvailable : l10n.analyticsPercent(value);

  /// A count that may be unknown.
  String optionalCount(int? value) =>
      value == null ? l10n.analyticsNone : count(value);
}
