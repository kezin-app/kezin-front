import 'package:client_feed/src/common/location/data/api/kezin_catalog_districts_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated districts client on the public API client: guests choose a
/// district too.
@module
abstract class DistrictsApiModule {
  @lazySingleton
  KezinCatalogDistrictsApi districtsApi(
    @Named('publicApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(KezinCatalogDistrictsApi.new);
}
