import 'package:admin_api/admin_api.dart';
import 'package:admin_places/src/common/data/fakes/fake_admin_api_error.dart';
import 'package:admin_places/src/common/data/fakes/fake_place_catalog.dart';
import 'package:admin_places/src/common/data/fakes/fake_place_response_x.dart';
import 'package:admin_places/src/common/domain/entities/place_rules.dart';
import 'package:admin_places/src/features/places/data/datasources/place_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// A seeded stand-in for the place operations
/// (`AdminBackend.fakeEnvironment`, offline work and tests). It plays the
/// server: it lists the catalog sorted and narrowed
/// (`INVALID_SORT_KEY` for an unknown key), works out the 90-day flag from the
/// confirmation date, and archives and restores places (`PLACE_NOT_FOUND`,
/// `PLACE_ARCHIVED`, `PLACE_NOT_ARCHIVED`, `VALIDATION_ERROR` for a reason
/// outside 5 to 1000 characters) (BRQ-13 S6; D-13). It reads and writes the
/// shared [FakePlaceCatalog].
@LazySingleton(
  as: PlaceRemoteDataSource,
  env: [AdminBackend.fakeEnvironment],
)
class FakePlaceRemoteDataSource implements PlaceRemoteDataSource {
  FakePlaceRemoteDataSource(FakePlaceCatalog catalog)
    : this.withDelay(catalog, delay: const Duration(milliseconds: 300));

  FakePlaceRemoteDataSource.withDelay(
    this._catalog, {
    this.delay = Duration.zero,
  });

  final FakePlaceCatalog _catalog;
  final Duration delay;

  static const _path = '/v1/admin/places';

  @override
  Future<AdminPlacePageResponse> list({
    required int pageNumber,
    required int limit,
    required String sortKey,
    required AdminUsersListAccountDeletionsSortingMethod sortingMethod,
    AdminPlaceState? state,
    bool? notChecked90Days,
  }) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (!const {'name', 'checked_at', 'updated_at'}.contains(sortKey)) {
      throw _error('GET', 422, 'INVALID_SORT_KEY');
    }
    final filtered = [
      for (final place in _catalog.all.map(_catalog.withFlag))
        if ((state == null || place.state == state) &&
            (notChecked90Days != true || place.notChecked90Days))
          place,
    ];
    int compare(AdminPlaceResponse a, AdminPlaceResponse b) {
      switch (sortKey) {
        case 'checked_at':
          // A place never confirmed comes first when ascending.
          return (a.checkedAt ?? '').compareTo(b.checkedAt ?? '');
        case 'updated_at':
          return a.updatedAt.compareTo(b.updatedAt);
        default:
          return a.names.ru.toLowerCase().compareTo(b.names.ru.toLowerCase());
      }
    }

    filtered.sort(
      (a, b) => sortingMethod == AdminUsersListAccountDeletionsSortingMethod.asc
          ? compare(a, b)
          : compare(b, a),
    );
    final pages = filtered.isEmpty ? 1 : (filtered.length / limit).ceil();
    final page = pageNumber.clamp(1, pages);
    final items = filtered.skip((page - 1) * limit).take(limit).toList();
    return AdminPlacePageResponse(
      items: [for (final place in items) _item(place)],
      pagination: PaginationMeta(
        page: page,
        limit: limit,
        totalItems: filtered.length,
        totalPages: pages,
        hasNext: page < pages,
        hasPrevious: page > 1,
      ),
    );
  }

  @override
  Future<AdminPlaceResponse> archive({
    required String placeId,
    required AdminPlaceReasonRequest body,
  }) => _change(placeId, body, archive: true);

  @override
  Future<AdminPlaceResponse> restore({
    required String placeId,
    required AdminPlaceReasonRequest body,
  }) => _change(placeId, body, archive: false);

  Future<AdminPlaceResponse> _change(
    String placeId,
    AdminPlaceReasonRequest body, {
    required bool archive,
  }) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final place = _catalog.byId(placeId);
    final suffix = archive ? '/archive' : '/restore';
    if (place == null) throw _error('POST', 404, 'PLACE_NOT_FOUND', suffix);
    final archived = place.state == AdminPlaceState.archived;
    if (archive && archived) {
      throw _error('POST', 409, 'PLACE_ARCHIVED', suffix);
    }
    if (!archive && !archived) {
      throw _error('POST', 409, 'PLACE_NOT_ARCHIVED', suffix);
    }
    final reason = body.reason.trim();
    if (reason.length < PlaceRules.reasonMinLength ||
        reason.length > PlaceRules.reasonMaxLength) {
      throw _error('POST', 422, 'VALIDATION_ERROR', suffix);
    }
    final now = _catalog.now;
    final changed = _catalog.withFlag(
      place.copyWith(
        state: archive ? AdminPlaceState.archived : AdminPlaceState.active,
        archivedAt: archive ? now : null,
        clearArchivedAt: !archive,
        updatedAt: now,
      ),
    );
    _catalog.save(changed);
    return changed;
  }

  AdminPlaceListItem _item(AdminPlaceResponse place) => AdminPlaceListItem(
    placeId: place.placeId,
    name: place.names.ru,
    kind: place.kind,
    subtype: place.subtype,
    district: place.district,
    state: place.state,
    cover: place.photos.isEmpty ? null : place.photos.first.image,
    checkedAt: place.checkedAt,
    notChecked90Days: place.notChecked90Days,
    updatedAt: place.updatedAt,
  );

  DioException _error(
    String method,
    int status,
    String code, [
    String suffix = '',
  ]) => fakeAdminApiError(
    path: '$_path$suffix',
    method: method,
    statusCode: status,
    errorCode: code,
  );
}
