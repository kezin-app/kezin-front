import 'package:client_safety/gen/assets.gen.dart';
import 'package:client_safety/gen/l10n/client_safety_localizations.dart';
import 'package:flutter/widgets.dart';

extension ClientSafetyContextX on BuildContext {
  ClientSafetyLocalizations get l10n => ClientSafetyLocalizations.of(this);

  $AssetsClientSafetyGen get assets => Assets.clientSafety;
}
