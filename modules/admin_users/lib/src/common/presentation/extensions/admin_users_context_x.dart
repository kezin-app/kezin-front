import 'package:admin_users/gen/assets.gen.dart';
import 'package:admin_users/gen/l10n/admin_users_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

extension AdminUsersContextX on BuildContext {
  AdminUsersLocalizations get l10n => AdminUsersLocalizations.of(this);

  $AssetsAdminUsersGen get assets => Assets.adminUsers;

  /// A whole number grouped as the interface language writes it.
  String formatCount(int value) =>
      NumberFormat.decimalPattern(l10n.localeName).format(value);
}
