import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:intl/intl.dart';

/// Writes the time of an alert in the interface language.
class StaffAlertFormatter {
  const StaffAlertFormatter(this.l10n);

  final AdminModerationLocalizations l10n;

  String dateTime(DateTime value) =>
      DateFormat.yMMMd(l10n.localeName).add_Hm().format(value.toLocal());
}
