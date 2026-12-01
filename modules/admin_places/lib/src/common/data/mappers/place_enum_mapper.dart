import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_places/src/common/domain/entities/place_enums.dart';

extension PlaceKindApiX on api.AdminPlaceKind {
  PlaceKind toEntity() => switch (this) {
    api.AdminPlaceKind.nature => PlaceKind.nature,
    api.AdminPlaceKind.venue => PlaceKind.venue,
  };
}

extension PlaceSubtypeApiX on api.AdminPlaceSubtype {
  PlaceSubtype toEntity() => switch (this) {
    api.AdminPlaceSubtype.mountain => PlaceSubtype.mountain,
    api.AdminPlaceSubtype.trail => PlaceSubtype.trail,
    api.AdminPlaceSubtype.park => PlaceSubtype.park,
    api.AdminPlaceSubtype.lake => PlaceSubtype.lake,
    api.AdminPlaceSubtype.cafe => PlaceSubtype.cafe,
    api.AdminPlaceSubtype.anticafe => PlaceSubtype.anticafe,
    api.AdminPlaceSubtype.sportsHall => PlaceSubtype.sportsHall,
    api.AdminPlaceSubtype.studio => PlaceSubtype.studio,
    api.AdminPlaceSubtype.other => PlaceSubtype.other,
  };
}

extension PlaceStateApiX on api.AdminPlaceState {
  PlaceState toEntity() => switch (this) {
    api.AdminPlaceState.active => PlaceState.active,
    api.AdminPlaceState.archived => PlaceState.archived,
  };
}

extension PlaceStateEntityX on PlaceState {
  api.AdminPlaceState toApi() => switch (this) {
    PlaceState.active => api.AdminPlaceState.active,
    PlaceState.archived => api.AdminPlaceState.archived,
  };
}

extension PlaceKindEntityX on PlaceKind {
  api.AdminPlaceKind toApi() => switch (this) {
    PlaceKind.nature => api.AdminPlaceKind.nature,
    PlaceKind.venue => api.AdminPlaceKind.venue,
  };
}

extension PlaceSubtypeEntityX on PlaceSubtype {
  api.AdminPlaceSubtype toApi() => switch (this) {
    PlaceSubtype.mountain => api.AdminPlaceSubtype.mountain,
    PlaceSubtype.trail => api.AdminPlaceSubtype.trail,
    PlaceSubtype.park => api.AdminPlaceSubtype.park,
    PlaceSubtype.lake => api.AdminPlaceSubtype.lake,
    PlaceSubtype.cafe => api.AdminPlaceSubtype.cafe,
    PlaceSubtype.anticafe => api.AdminPlaceSubtype.anticafe,
    PlaceSubtype.sportsHall => api.AdminPlaceSubtype.sportsHall,
    PlaceSubtype.studio => api.AdminPlaceSubtype.studio,
    PlaceSubtype.other => api.AdminPlaceSubtype.other,
  };
}
