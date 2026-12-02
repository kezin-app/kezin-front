import 'package:client_feed/src/common/popular_places/data/api/kezin_popular_places_api.dart';
import 'package:injectable/injectable.dart';

/// The `places_list_places` operation of the generated `/v1` client.
abstract interface class PopularPlacesRemoteDataSource {
  Future<PlaceCardPageResponse> listPlaces({
    required int limit,
    String? cityId,
  });
}

@Singleton(as: PopularPlacesRemoteDataSource)
class PopularPlacesRemoteDataSourceImpl
    implements PopularPlacesRemoteDataSource {
  PopularPlacesRemoteDataSourceImpl(this._api);

  final KezinPopularPlacesApi _api;

  @override
  Future<PlaceCardPageResponse> listPlaces({
    required int limit,
    String? cityId,
  }) => _api.places.placesListPlaces(
    pageNumber: 1,
    limit: limit,
    sortKey: 'popularity',
    cityId: cityId,
  );
}
