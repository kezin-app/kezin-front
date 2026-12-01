import 'package:admin_compliance/gen/l10n/admin_compliance_localizations.dart';
import 'package:intl/intl.dart';

/// Writes the server's timestamps in the interface language. Display only:
/// no date or deadline is computed from them on the client.
class ComplianceFormatter {
  const ComplianceFormatter(this.l10n);

  final AdminComplianceLocalizations l10n;

  /// A whole number grouped as the interface language writes it.
  String count(int value) =>
      NumberFormat.decimalPattern(l10n.localeName).format(value);

  /// A local date and time, for example "Dec 1, 2026, 10:00".
  String dateTime(DateTime value) =>
      DateFormat.yMMMd(l10n.localeName).add_Hm().format(value.toLocal());

  /// [dateTime] of [value], or [none] when there is none.
  String dateTimeOr(DateTime? value, String none) =>
      value == null ? none : dateTime(value);

  /// A date, for example "Dec 1, 2026".
  String date(DateTime value) =>
      DateFormat.yMMMd(l10n.localeName).format(value.toLocal());

  /// A server `date` (`2026-12-01`) as a date, or the text itself when it
  /// does not parse.
  String dateText(String value) {
    final parsed = DateTime.tryParse(value);
    return parsed == null
        ? value
        : DateFormat.yMMMd(l10n.localeName).format(parsed);
  }
}
