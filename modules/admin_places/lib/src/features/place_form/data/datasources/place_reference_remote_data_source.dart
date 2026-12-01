import 'package:admin_api/admin_api.dart' show CatalogItem;

/// The reference data the place form offers and the address search the map
/// point is taken from. The admin contract has no operation for them: the
/// cities, districts and categories are `/v1/catalogs/*` and the search is
/// `/v1/geo/search`, outside `/v1/admin`, so `modules/admin_api` has no
/// client for them. `FakePlaceReferenceRemoteDataSource` serves this until the
/// architect settles it (see the decisions log).
abstract class PlaceReferenceRemoteDataSource {
  Future<List<CatalogItem>> cities();

  Future<List<CatalogItem>> districts(String cityId);

  Future<List<CatalogItem>> categories();

  Future<List<PlaceGeoMatch>> searchLocations(String query);
}

/// One match of the address search.
class PlaceGeoMatch {
  const PlaceGeoMatch({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final String address;
  final double latitude;
  final double longitude;
}
