import 'package:client_events/gen/assets.gen.dart';
import 'package:client_events/gen/l10n/client_events_localizations.dart';
import 'package:flutter/widgets.dart';

extension ClientEventsContextX on BuildContext {
  ClientEventsLocalizations get l10n => ClientEventsLocalizations.of(this);

  $AssetsClientEventsGen get assets => Assets.clientEvents;
}
