import 'package:admin_api/admin_api.dart'
    show AdminApi, CatalogItem, adminApiDioName;
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// The reference data the place form offers and the address search the map
/// point is taken from. The cities, districts and categories are the public
/// `/v1/catalogs/*` endpoints, which the admin contract does not list, so
/// [PlaceReferenceRemoteDataSourceImpl] reads them with the admin Dio
/// (decision of 2026-12-06 in `admin-autonomous-decisions.md`). The search is
/// `admin_geo_search_addresses` on the generated client, which sends the
/// staff bearer.
abstract class PlaceReferenceRemoteDataSource {
  Future<List<CatalogItem>> cities();

  Future<List<CatalogItem>> districts(String cityId);

  Future<List<CatalogItem>> categories();

  Future<List<PlaceGeoMatch>> searchLocations(String query);
}

/// Reads the public catalog endpoints and the staff address search.
@LazySingleton(as: PlaceReferenceRemoteDataSource)
class PlaceReferenceRemoteDataSourceImpl
    implements PlaceReferenceRemoteDataSource {
  PlaceReferenceRemoteDataSourceImpl(
    @Named(adminApiDioName) this._dio,
    this._api,
  );

  /// Catalogs are small; one page of the maximum size holds a whole list.
  static const _limit = 100;

  /// Matches shown under the search field.
  static const _searchLimit = 10;

  final Dio _dio;
  final AdminApi _api;

  @override
  Future<List<CatalogItem>> cities() => _items('/v1/catalogs/cities');

  @override
  Future<List<CatalogItem>> districts(String cityId) =>
      _items('/v1/catalogs/cities/$cityId/districts');

  @override
  Future<List<CatalogItem>> categories() => _items('/v1/catalogs/categories');

  @override
  Future<List<PlaceGeoMatch>> searchLocations(String query) async {
    final page = await _api.adminGeo.adminGeoSearchAddresses(
      q: query,
      limit: _searchLimit,
    );
    return [
      for (final item in page.items)
        PlaceGeoMatch(
          name: item.label,
          address: item.address.text,
          latitude: item.address.point.lat.toDouble(),
          longitude: item.address.point.lng.toDouble(),
        ),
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
