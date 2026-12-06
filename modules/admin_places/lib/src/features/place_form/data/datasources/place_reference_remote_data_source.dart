import 'package:admin_api/admin_api.dart'
    show AdminBackend, CatalogItem, adminApiDioName;
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// The reference data the place form offers and the address search the map
/// point is taken from. The admin contract has no operation for them: the
/// cities, districts and categories are the public `/v1/catalogs/*` endpoints
/// and the search is `/v1/geo/search`, outside `/v1/admin`, so
/// `modules/admin_api` has no generated client for them.
/// [PlaceReferenceRemoteDataSourceImpl] reads them with the admin Dio
/// (decision of 2026-12-06 in `admin-autonomous-decisions.md`).
abstract class PlaceReferenceRemoteDataSource {
  Future<List<CatalogItem>> cities();

  Future<List<CatalogItem>> districts(String cityId);

  Future<List<CatalogItem>> categories();

  Future<List<PlaceGeoMatch>> searchLocations(String query);
}

/// Reads the public catalog and geo endpoints on the admin Dio. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment`.
///
/// `/v1/geo/search` declares the user bearer; the admin Dio sends the staff
/// bearer, so the backend may refuse the search until it accepts staff tokens.
@LazySingleton(
  as: PlaceReferenceRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
class PlaceReferenceRemoteDataSourceImpl
    implements PlaceReferenceRemoteDataSource {
  PlaceReferenceRemoteDataSourceImpl(@Named(adminApiDioName) this._dio);

  /// Catalogs are small; one page of the maximum size holds a whole list.
  static const _limit = 100;

  /// Matches shown under the search field.
  static const _searchLimit = 10;

  final Dio _dio;

  @override
  Future<List<CatalogItem>> cities() => _items('/v1/catalogs/cities');

  @override
  Future<List<CatalogItem>> districts(String cityId) =>
      _items('/v1/catalogs/cities/$cityId/districts');

  @override
  Future<List<CatalogItem>> categories() => _items('/v1/catalogs/categories');

  @override
  Future<List<PlaceGeoMatch>> searchLocations(String query) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/v1/geo/search',
      queryParameters: {'q': query, 'limit': _searchLimit},
    );
    final items = response.data?['items'] as List<dynamic>? ?? const [];
    return [
      for (final item in items.cast<Map<String, dynamic>>()) _match(item),
    ];
  }

  Future<List<CatalogItem>> _items(String path) async {
    final response = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: {
        'limit': _limit,
        'sort_key': 'position',
        'sorting_method': 'asc',
      },
    );
    final items = response.data?['items'] as List<dynamic>? ?? const [];
    return [
      for (final item in items.cast<Map<String, dynamic>>())
        CatalogItem(id: item['id'] as String, name: item['name'] as String),
    ];
  }

  static PlaceGeoMatch _match(Map<String, dynamic> item) {
    final address = item['address'] as Map<String, dynamic>;
    final point = address['point'] as Map<String, dynamic>;
    return PlaceGeoMatch(
      name: item['label'] as String,
      address: address['text'] as String,
      latitude: (point['lat'] as num).toDouble(),
      longitude: (point['lng'] as num).toDouble(),
    );
  }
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
