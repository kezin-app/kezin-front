import 'package:admin_moderation/gen/assets.gen.dart';
import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:flutter/widgets.dart';

extension AdminModerationContextX on BuildContext {
  AdminModerationLocalizations get l10n =>
      AdminModerationLocalizations.of(this);

  $AssetsAdminModerationGen get assets => Assets.adminModeration;
}
