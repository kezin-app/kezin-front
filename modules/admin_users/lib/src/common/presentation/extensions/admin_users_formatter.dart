import 'package:admin_users/gen/l10n/admin_users_localizations.dart';
import 'package:intl/intl.dart';

/// Writes the server's timestamps in the interface language, in the same
/// form as the other sections of the admin. Display only: no date or
/// deadline is computed from them on the client.
class AdminUsersFormatter {
  const AdminUsersFormatter(this.l10n);

  final AdminUsersLocalizations l10n;

  /// A local date and time, for example "Dec 10, 2026 10:30".
  String dateTime(DateTime value) =>
      DateFormat.yMMMd(l10n.localeName).add_Hm().format(value.toLocal());

  /// A server `date` (`2026-12-10`) as a date, for example "Dec 10, 2026",
  /// or the text itself when it does not parse.
  String dateText(String value) {
    final parsed = DateTime.tryParse(value);
    return parsed == null
        ? value
        : DateFormat.yMMMd(l10n.localeName).format(parsed);
  }
}
