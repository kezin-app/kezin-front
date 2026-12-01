import 'package:client_feed/src/common/location/data/api/kezin_catalog_districts_api.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// `catalogs_list_districts` of the generated `/v1` client.
abstract interface class DistrictsRemoteDataSource {
  Future<CatalogDistrictPageResponse> list({
    required String cityId,
    required String languageCode,
  });
}

@Singleton(as: DistrictsRemoteDataSource)
class DistrictsRemoteDataSourceImpl implements DistrictsRemoteDataSource {
  DistrictsRemoteDataSourceImpl(this._api);

  /// A city has a handful of districts (Almaty: 8); one page holds them.
  static const pageSize = 100;

  final KezinCatalogDistrictsApi _api;

  @override
  Future<CatalogDistrictPageResponse> list({
    required String cityId,
    required String languageCode,
  }) => _api.catalogs.catalogsListDistricts(
    cityId: cityId,
    pageNumber: 1,
    limit: pageSize,
    options: Options(headers: {'Accept-Language': languageCode}),
  );
}
