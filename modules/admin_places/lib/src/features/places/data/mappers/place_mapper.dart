import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_places/src/common/domain/entities/place_enums.dart';
import 'package:admin_places/src/features/places/domain/entities/place.dart';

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

extension PlaceMapper on api.AdminPlaceListItem {
  Place toEntity() => Place(
    placeId: placeId,
    name: name,
    kind: kind.toEntity(),
    subtype: subtype.toEntity(),
    district: district?.name,
    state: state.toEntity(),
    checkedAt: checkedAt,
    notChecked90Days: notChecked90Days,
    updatedAt: updatedAt,
  );
}

extension PlacePageMapper on api.AdminPlacePageResponse {
  PlacePage toEntity() => PlacePage(
    items: [for (final item in items) item.toEntity()],
    page: pagination.page,
    totalPages: pagination.totalPages < 1 ? 1 : pagination.totalPages,
    totalItems: pagination.totalItems,
  );
}
