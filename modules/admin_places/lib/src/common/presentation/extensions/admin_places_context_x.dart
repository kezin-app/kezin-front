import 'package:admin_places/gen/assets.gen.dart';
import 'package:admin_places/gen/l10n/admin_places_localizations.dart';
import 'package:flutter/widgets.dart';

extension AdminPlacesContextX on BuildContext {
  AdminPlacesLocalizations get l10n => AdminPlacesLocalizations.of(this);

  $AssetsAdminPlacesGen get assets => Assets.adminPlaces;
}
