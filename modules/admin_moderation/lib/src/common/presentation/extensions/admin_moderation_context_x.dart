import 'package:admin_moderation/gen/assets.gen.dart';
import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

extension AdminModerationContextX on BuildContext {
  AdminModerationLocalizations get l10n =>
      AdminModerationLocalizations.of(this);

  $AssetsAdminModerationGen get assets => Assets.adminModeration;

  /// A whole number grouped as the interface language writes it.
  String formatCount(int value) =>
      NumberFormat.decimalPattern(l10n.localeName).format(value);
}
