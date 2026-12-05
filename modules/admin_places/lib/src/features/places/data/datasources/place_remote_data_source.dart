import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// `admin_places_list_places`, `admin_places_archive_place` and
/// `admin_places_restore_place`: answers with the generated client's types or
/// throws what it throws (a `DioException`).
abstract class PlaceRemoteDataSource {
  Future<AdminPlacePageResponse> list({
    required int pageNumber,
    required int limit,
    required String sortKey,
    required AdminUsersListAccountDeletionsSortingMethod sortingMethod,
    AdminPlaceState? state,
    bool? notChecked90Days,
  });

  Future<AdminPlaceResponse> archive({
    required String placeId,
    required AdminPlaceReasonRequest body,
  });

  Future<AdminPlaceResponse> restore({
    required String placeId,
    required AdminPlaceReasonRequest body,
  });
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(as: PlaceRemoteDataSource, env: [AdminBackend.realEnvironment])
class PlaceRemoteDataSourceImpl implements PlaceRemoteDataSource {
  PlaceRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminPlacePageResponse> list({
    required int pageNumber,
    required int limit,
    required String sortKey,
    required AdminUsersListAccountDeletionsSortingMethod sortingMethod,
    AdminPlaceState? state,
    bool? notChecked90Days,
  }) => _api.adminPlaces.adminPlacesListPlaces(
    pageNumber: pageNumber,
    limit: limit,
    sortKey: sortKey,
    sortingMethod: sortingMethod,
    state: state,
    notChecked90Days: notChecked90Days,
  );

  @override
  Future<AdminPlaceResponse> archive({
    required String placeId,
    required AdminPlaceReasonRequest body,
  }) => _api.adminPlaces.adminPlacesArchivePlace(placeId: placeId, body: body);

  @override
  Future<AdminPlaceResponse> restore({
    required String placeId,
    required AdminPlaceReasonRequest body,
  }) => _api.adminPlaces.adminPlacesRestorePlace(placeId: placeId, body: body);
}
