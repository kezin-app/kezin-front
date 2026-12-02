import 'package:client_feed/src/common/popular_places/data/api/kezin_popular_places_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated places client on the public API client: guests see the
/// popular places too.
@module
abstract class PopularPlacesApiModule {
  @lazySingleton
  KezinPopularPlacesApi popularPlacesApi(
    @Named('publicApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(KezinPopularPlacesApi.new);
}
