import 'package:admin_places/gen/l10n/admin_places_localizations.dart';
import 'package:admin_places/src/common/domain/entities/place_enums.dart';

extension PlaceKindLabelX on PlaceKind {
  String label(AdminPlacesLocalizations l10n) => switch (this) {
    PlaceKind.nature => l10n.placeKindNature,
    PlaceKind.venue => l10n.placeKindVenue,
  };
}

extension PlaceSubtypeLabelX on PlaceSubtype {
  String label(AdminPlacesLocalizations l10n) => switch (this) {
    PlaceSubtype.mountain => l10n.placeSubtypeMountain,
    PlaceSubtype.trail => l10n.placeSubtypeTrail,
    PlaceSubtype.park => l10n.placeSubtypePark,
    PlaceSubtype.lake => l10n.placeSubtypeLake,
    PlaceSubtype.cafe => l10n.placeSubtypeCafe,
    PlaceSubtype.anticafe => l10n.placeSubtypeAnticafe,
    PlaceSubtype.sportsHall => l10n.placeSubtypeSportsHall,
    PlaceSubtype.studio => l10n.placeSubtypeStudio,
    PlaceSubtype.other => l10n.placeSubtypeOther,
  };
}

extension PlaceStateLabelX on PlaceState {
  String label(AdminPlacesLocalizations l10n) => switch (this) {
    PlaceState.active => l10n.placeStateActive,
    PlaceState.archived => l10n.placeStateArchived,
  };
}
