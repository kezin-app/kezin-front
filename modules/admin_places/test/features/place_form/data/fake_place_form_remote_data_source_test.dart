import 'dart:convert';

import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_places/common/data/fakes/fake_place_catalog.dart';
import 'package:admin_test_support/src/admin_places/features/place_form/data/datasources/fake_place_form_remote_data_source.dart';
import 'package:admin_test_support/src/admin_places/features/place_form/data/datasources/fake_place_reference_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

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

class _Session implements AdminStaffSessionContract {
  @override
  AdminCurrentStaff? get currentStaff => const AdminCurrentStaff(
    userId: 'staff-7',
    email: 'a@example.test',
    displayName: 'Aigerim',
    role: AdminStaffRole.moderator,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _day = [AdminPlaceInterval(opens: '10:00', closes: '22:00')];
const _week = AdminPlaceWeeklyHours(
  monday: _day,
  tuesday: _day,
  wednesday: _day,
  thursday: _day,
  friday: _day,
  saturday: [],
  sunday: [],
);

AdminPlaceUpsertRequest _request({
  AdminPlaceKind kind = AdminPlaceKind.venue,
  AdminPlaceWeeklyHours? hours = _week,
  AdminPlaceAccess? access,
  List<AdminPlaceHoursException> exceptions = const [],
  String? districtId,
  List<String> categoryIds = const [],
  List<AdminPlacePhotoInput> photos = const [],
  bool confirm = false,
  AdminPlaceText? howToGet,
  String address = 'Dostyk Ave 120, Almaty',
}) => AdminPlaceUpsertRequest(
  cityId: FakePlaceCatalog.cityId,
  districtId: districtId,
  kind: kind,
  subtype: kind == AdminPlaceKind.venue
      ? AdminPlaceSubtype.cafe
      : AdminPlaceSubtype.park,
  names: const AdminPlaceNames(ru: 'Кафе', kk: 'Кафе', en: 'Cafe'),
  shortDescription: null,
  description: null,
  address: address,
  point: const GeoPoint(lat: 43.23, lng: 76.95),
  openingHours: kind == AdminPlaceKind.venue ? hours : null,
  hoursExceptions: exceptions,
  access: kind == AdminPlaceKind.nature ? access : null,
  howToGet: howToGet,
  tips: null,
  photos: photos,
  categoryIds: categoryIds,
  confirmChecked: confirm,
);

const _access = AdminPlaceAccess(
  seasonText: null,
  seasonStart: null,
  seasonEnd: null,
  entryText: null,
  passRequired: true,
);

void main() {
  late DateTime now;
  late FakePlaceCatalog catalog;
  late FakePlaceFormRemoteDataSource source;

  setUp(() {
    now = DateTime.utc(2026, 12, 1, 10);
    catalog = FakePlaceCatalog.withClock(() => now);
    source = FakePlaceFormRemoteDataSource.withDelay(catalog, _Session());
  });

  test('creates a venue confirmed today and reads it back', () async {
    final created = await source.create(_request());
    expect(created.state, AdminPlaceState.active);
    expect(created.checkedAt, '2026-12-01');
    expect(created.notChecked90Days, isFalse);
    expect(created.createdBy?.displayName, 'Aigerim');
    final read = await source.get(created.placeId);
    expect(read.names.ru, 'Кафе');
    expect(catalog.all, hasLength(9));
  });

  test('creates a nature place with access rules', () async {
    final created = await source.create(
      _request(kind: AdminPlaceKind.nature, access: _access),
    );
    expect(created.access?.passRequired, isTrue);
    expect(created.openingHours, isNull);
  });

  test('derives the district from the point when none is sent', () async {
    final created = await source.create(_request());
    expect(created.district, isNotNull);
    final chosen = await source.create(
      _request(
        districtId: FakePlaceReferenceRemoteDataSource.districtId('Medeusky'),
      ),
    );
    expect(chosen.district?.name, 'Medeusky');
  });

  test(
    'a venue without hours and a nature place without access are refused',
    () {
      expect(
        source.create(_request(hours: null)),
        _failsWith(422, 'PLACE_KIND_FIELDS_INVALID'),
      );
      expect(
        source.create(_request(kind: AdminPlaceKind.nature)),
        _failsWith(422, 'PLACE_KIND_FIELDS_INVALID'),
      );
    },
  );

  test('hours that do not add up are refused', () {
    const empty = AdminPlaceWeeklyHours(
      monday: [],
      tuesday: [],
      wednesday: [],
      thursday: [],
      friday: [],
      saturday: [],
      sunday: [],
    );
    expect(
      source.create(_request(hours: empty)),
      _failsWith(422, 'PLACE_HOURS_INVALID'),
    );
    expect(
      source.create(
        _request(
          exceptions: const [
            AdminPlaceHoursException(
              date: '2026-12-31',
              isClosed: true,
              intervals: [],
              note: null,
            ),
            AdminPlaceHoursException(
              date: '2026-12-31',
              isClosed: true,
              intervals: [],
              note: null,
            ),
          ],
        ),
      ),
      _failsWith(422, 'PLACE_HOURS_INVALID'),
    );
  });

  test('an unknown category or a blank name is refused', () {
    expect(
      source.create(_request(categoryIds: ['category-unknown'])),
      _failsWith(422, 'CATALOG_ITEM_INVALID'),
    );
    expect(
      source.create(_request(address: 'x')),
      _failsWith(422, 'VALIDATION_ERROR'),
    );
  });

  test('a photo needs alt text in the three languages', () {
    catalog.registerMedia('media-1');
    expect(
      source.create(
        _request(
          photos: const [
            AdminPlacePhotoInput(
              mediaId: 'media-1',
              altText: AdminPlaceAltText(ru: 'Фото', kk: null, en: 'Photo'),
            ),
          ],
        ),
      ),
      _failsWith(422, 'PLACE_PHOTO_ALT_TEXT_REQUIRED'),
    );
  });

  Future<AdminPlaceResponse> update(
    String placeId,
    AdminPlaceUpsertRequest body, {
    DateTime? expectedUpdatedAt,
  }) => source.update(
    placeId,
    AdminPlaceUpdateRequest.fromJson(
      jsonDecode(
        jsonEncode({
          ...body.toJson(),
          'expected_updated_at':
              (expectedUpdatedAt ??
                      catalog.byId(placeId)?.updatedAt ??
                      DateTime.utc(2026))
                  .toUtc()
                  .toIso8601String(),
        }),
      ) as Map<String, Object?>,
    ),
  );

  group('update', () {
    test('a change that starts from an older version is refused', () {
      expect(
        update(
          'place-4',
          _request(),
          expectedUpdatedAt: DateTime.utc(2020),
        ),
        _failsWith(409, 'PLACE_CHANGED'),
      );
    });

    test(
      'a change of the hours moves the confirmation date to today',
      () async {
        // place-5 was confirmed 95 days ago and is flagged.
        expect(catalog.byId('place-5')?.notChecked90Days, isTrue);
        final updated = await update(
          'place-5',
          _request(
            hours: const AdminPlaceWeeklyHours(
              monday: _day,
              tuesday: [],
              wednesday: [],
              thursday: [],
              friday: [],
              saturday: [],
              sunday: [],
            ),
          ),
        );
        expect(updated.checkedAt, '2026-12-01');
        expect(updated.notChecked90Days, isFalse);
      },
    );

    test('a change of the texts alone keeps the confirmation date', () async {
      final before = catalog.byId('place-4');
      final updated = await update(
        'place-4',
        _request(
          hours: before?.openingHours,
          howToGet: const AdminPlaceText(ru: 'Автобус 12', kk: null, en: null),
        ),
      );
      expect(updated.checkedAt, before?.checkedAt);
      expect(updated.howToGet?.ru, 'Автобус 12');
    });

    test('confirm_checked moves the date with nothing else changed', () async {
      final before = catalog.byId('place-5');
      final updated = await update(
        'place-5',
        _request(hours: before?.openingHours, confirm: true),
      );
      expect(updated.checkedAt, '2026-12-01');
    });

    test('an archived place cannot be changed and a missing one is 404', () {
      expect(
        update('place-6', _request()),
        _failsWith(409, 'PLACE_ARCHIVED'),
      );
      expect(
        update('nope', _request()),
        _failsWith(404, 'PLACE_NOT_FOUND'),
      );
    });
  });

  test('searches the known places by name or address', () async {
    final reference = FakePlaceReferenceRemoteDataSource.withDelay();
    expect(await reference.searchLocations('kok'), hasLength(1));
    expect(await reference.searchLocations('almaty'), hasLength(4));
    expect(await reference.searchLocations('zzz'), isEmpty);
    expect(await reference.cities(), hasLength(1));
    expect(await reference.districts(FakePlaceCatalog.cityId), isNotEmpty);
    expect(await reference.districts('other'), isEmpty);
    expect(await reference.categories(), hasLength(5));
  });
}
