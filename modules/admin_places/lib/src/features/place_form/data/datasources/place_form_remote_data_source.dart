import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// `admin_places_get_place`, `admin_places_create_place` and
/// `admin_places_update_place`: answers with the generated client's types or
/// throws what it throws (a `DioException`).
abstract class PlaceFormRemoteDataSource {
  Future<AdminPlaceResponse> get(String placeId);

  Future<AdminPlaceResponse> create(AdminPlaceUpsertRequest body);

  Future<AdminPlaceResponse> update(
    String placeId,
    AdminPlaceUpsertRequest body,
  );
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(
  as: PlaceFormRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
class PlaceFormRemoteDataSourceImpl implements PlaceFormRemoteDataSource {
  PlaceFormRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminPlaceResponse> get(String placeId) =>
      _api.adminPlaces.adminPlacesGetPlace(placeId: placeId);

  @override
  Future<AdminPlaceResponse> create(AdminPlaceUpsertRequest body) =>
      _api.adminPlaces.adminPlacesCreatePlace(body: body);

  @override
  Future<AdminPlaceResponse> update(
    String placeId,
    AdminPlaceUpsertRequest body,
  ) => _api.adminPlaces.adminPlacesUpdatePlace(placeId: placeId, body: body);
}
