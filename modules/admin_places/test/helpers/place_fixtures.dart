import 'package:admin_places/src/common/domain/entities/place_enums.dart';
import 'package:admin_places/src/features/places/domain/entities/place.dart';

final DateTime fixtureNow = DateTime.utc(2026, 12, 1, 10);

Place place({
  String id = 'place-1',
  String name = 'Big Almaty Lake',
  PlaceKind kind = PlaceKind.nature,
  PlaceSubtype subtype = PlaceSubtype.lake,
  String? district = 'Almalinsky',
  PlaceState state = PlaceState.active,
  String? checkedAt = '2026-11-20',
  bool flagged = false,
}) => Place(
  placeId: id,
  name: name,
  kind: kind,
  subtype: subtype,
  district: district,
  state: state,
  checkedAt: checkedAt,
  notChecked90Days: flagged,
  updatedAt: fixtureNow.subtract(const Duration(days: 3)),
);

PlacePage placePage(
  List<Place> items, {
  int page = 1,
  int totalPages = 1,
  bool canManage = true,
}) => PlacePage(
  items: items,
  page: page,
  totalPages: totalPages,
  totalItems: items.length,
  canManage: canManage,
);
