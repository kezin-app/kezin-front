import 'package:admin_events/gen/assets.gen.dart';
import 'package:admin_events/gen/l10n/admin_events_localizations.dart';
import 'package:flutter/widgets.dart';

extension AdminEventsContextX on BuildContext {
  AdminEventsLocalizations get l10n => AdminEventsLocalizations.of(this);

  $AssetsAdminEventsGen get assets => Assets.adminEvents;
}
