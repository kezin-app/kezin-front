import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_places/src/common/data/mappers/place_enum_mapper.dart';
import 'package:admin_places/src/features/places/domain/entities/place.dart';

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
