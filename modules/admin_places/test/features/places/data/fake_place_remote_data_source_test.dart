import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_places/common/data/fakes/fake_place_catalog.dart';
import 'package:admin_test_support/src/admin_places/features/places/data/datasources/fake_place_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

String? _errorCode(Object? body) {
  if (body is! Map<String, Object?>) return null;
  final details = body['details'];
  return details is Map<String, Object?>
      ? details['error_code'] as String?
      : null;
}

Matcher _failsWith(int status, String code) => throwsA(
  isA<DioException>()
      .having((e) => e.response?.statusCode, 'status', status)
      .having((e) => _errorCode(e.response?.data), 'error_code', code),
);

Future<AdminPlacePageResponse> _list(
  FakePlaceRemoteDataSource source, {
  String sortKey = 'name',
  AdminUsersListAccountDeletionsSortingMethod method =
      AdminUsersListAccountDeletionsSortingMethod.asc,
  AdminPlaceState? state,
  bool? notChecked,
  int page = 1,
  int limit = 20,
}) => source.list(
  pageNumber: page,
  limit: limit,
  sortKey: sortKey,
  sortingMethod: method,
  state: state,
  notChecked90Days: notChecked,
);

const _reason = AdminPlaceReasonRequest(reason: 'Closed for repairs.');

void main() {
  final now = DateTime.utc(2026, 12, 1, 10);
  late FakePlaceCatalog catalog;
  late FakePlaceRemoteDataSource source;

  setUp(() {
    catalog = FakePlaceCatalog.withClock(() => now);
    source = FakePlaceRemoteDataSource.withDelay(catalog);
  });

  test('lists archived places too, sorted by name', () async {
    final page = await _list(source);
    expect(page.items, hasLength(8));
    final names = [for (final item in page.items) item.name];
    expect(
      names,
      [...names]..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase())),
    );
    expect(
      page.items.where((item) => item.state == AdminPlaceState.archived),
      hasLength(1),
    );
  });

  test('flags a place never confirmed or confirmed over 90 days ago', () async {
    final page = await _list(source, notChecked: true);
    final flagged = {for (final item in page.items) item.placeId};
    // place-2: 120 days, place-3: never, place-5: 95 days, place-6: 200 days.
    expect(flagged, {'place-2', 'place-3', 'place-5', 'place-6'});
    expect(page.items.every((item) => item.notChecked90Days), isTrue);
  });

  test('90 days exactly is not flagged, 91 is', () {
    expect(catalog.notChecked90Days('2026-09-02'), isFalse);
    expect(catalog.notChecked90Days('2026-09-01'), isTrue);
    expect(catalog.notChecked90Days(null), isTrue);
  });

  test('narrows by state', () async {
    final active = await _list(source, state: AdminPlaceState.active);
    final archived = await _list(source, state: AdminPlaceState.archived);
    expect(active.items, hasLength(7));
    expect(archived.items.single.placeId, 'place-6');
    expect(archived.pagination.totalItems, 1);
  });

  test('sorts by the confirmation date, never confirmed first', () async {
    final page = await _list(source, sortKey: 'checked_at');
    expect(page.items.first.placeId, 'place-3');
    expect(page.items.last.placeId, 'place-8');
    final desc = await _list(
      source,
      sortKey: 'checked_at',
      method: AdminUsersListAccountDeletionsSortingMethod.desc,
    );
    expect(desc.items.first.placeId, 'place-8');
  });

  test('sorts by the last change', () async {
    final page = await _list(source, sortKey: 'updated_at');
    expect(page.items.first.placeId, 'place-2');
    expect(page.items.last.placeId, 'place-8');
  });

  test('pages the list', () async {
    final page = await _list(source, limit: 3, page: 3);
    expect(page.items, hasLength(2));
    expect(page.pagination.totalPages, 3);
    expect(page.pagination.hasPrevious, isTrue);
    expect(page.pagination.hasNext, isFalse);
  });

  test('refuses an unknown sort key', () {
    expect(
      _list(source, sortKey: 'popularity'),
      _failsWith(422, 'INVALID_SORT_KEY'),
    );
  });

  test('archives an active place, then refuses to archive it again', () async {
    final archived = await source.archive(placeId: 'place-1', body: _reason);
    expect(archived.state, AdminPlaceState.archived);
    expect(archived.archivedAt, isNotNull);
    final page = await _list(source, state: AdminPlaceState.archived);
    expect(page.items.map((item) => item.placeId), contains('place-1'));
    expect(
      source.archive(placeId: 'place-1', body: _reason),
      _failsWith(409, 'PLACE_ARCHIVED'),
    );
  });

  test(
    'restores an archived place, then refuses to restore it again',
    () async {
      final restored = await source.restore(placeId: 'place-6', body: _reason);
      expect(restored.state, AdminPlaceState.active);
      expect(restored.archivedAt, isNull);
      expect(
        source.restore(placeId: 'place-6', body: _reason),
        _failsWith(409, 'PLACE_NOT_ARCHIVED'),
      );
    },
  );

  test('a missing place and a short reason are refused', () {
    expect(
      source.archive(placeId: 'nope', body: _reason),
      _failsWith(404, 'PLACE_NOT_FOUND'),
    );
    expect(
      source.archive(
        placeId: 'place-1',
        body: const AdminPlaceReasonRequest(reason: 'no'),
      ),
      _failsWith(422, 'VALIDATION_ERROR'),
    );
  });
}
