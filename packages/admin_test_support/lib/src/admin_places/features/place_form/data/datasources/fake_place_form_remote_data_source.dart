// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'dart:convert';

import 'package:admin_api/admin_api.dart';
import 'package:admin_places/src/features/place_form/data/datasources/place_form_remote_data_source.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_places/common/data/fakes/fake_place_catalog.dart';
import 'package:admin_test_support/src/admin_places/features/place_form/data/datasources/fake_place_reference_remote_data_source.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:dio/dio.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for the place operations
/// (tests only). It plays the
/// server: it refuses a venue without opening hours or a
/// nature place without access rules (`PLACE_KIND_FIELDS_INVALID`), hours that
/// do not add up (`PLACE_HOURS_INVALID`), a city, district or category it does
/// not know (`CATALOG_ITEM_INVALID`), photos over 10 or without alt text in
/// the three languages (`PLACE_PHOTO_INVALID`, `PLACE_PHOTO_ALT_TEXT_REQUIRED`)
/// and a change of an archived place (`PLACE_ARCHIVED`). It derives the
/// district from the point when none is sent, sets the confirmation date to
/// today when the hours, the exceptions or the access rules change or when
/// `confirm_checked` is true, and moves the last change (BRQ-13 S6; D-13;
/// Q-DISTRICT). It reads and writes the shared [FakePlaceCatalog].
class FakePlaceFormRemoteDataSource implements PlaceFormRemoteDataSource {
  FakePlaceFormRemoteDataSource(
    FakePlaceCatalog catalog,
    AdminStaffSessionContract session,
  ) : this.withDelay(
        catalog,
        session,
        delay: const Duration(milliseconds: 300),
      );

  FakePlaceFormRemoteDataSource.withDelay(
    this._catalog,
    this._session, {
    this.delay = Duration.zero,
  });

  final FakePlaceCatalog _catalog;
  final AdminStaffSessionContract? _session;
  final Duration delay;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const getOp = 'place_form.get';
  static const createOp = 'place_form.create';
  static const updateOp = 'place_form.update';

  static const _path = '/v1/admin/places';
  static const _fallbackStaff = AdminPlaceStaffRef(
    userId: 'fake-staff-moderator',
    displayName: 'Moderator',
  );

  @override
  Future<AdminPlaceResponse> get(String placeId) async {
    await _wait(getOp);
    final place = _catalog.byId(placeId);
    if (place == null) throw _error('GET', 404, 'PLACE_NOT_FOUND', placeId);
    return _catalog.withFlag(place);
  }

  @override
  Future<AdminPlaceResponse> create(AdminPlaceUpsertRequest body) async {
    await _wait(createOp);
    _validate(body, '');
    final now = _catalog.now;
    final staff = _staff();
    final place = _build(
      body,
      placeId: 'place-${_catalog.all.length + 1}',
      state: AdminPlaceState.active,
      checkedAt: _catalog.today,
      archivedAt: null,
      createdBy: staff,
      createdAt: now,
      updatedBy: staff,
      updatedAt: now,
    );
    _catalog.save(place);
    return place;
  }

  @override
  Future<AdminPlaceResponse> update(
    String placeId,
    AdminPlaceUpdateRequest request,
  ) async {
    await _wait(updateOp);
    // The replacement itself is the create body; the expected version is
    // checked on its own.
    final body = AdminPlaceUpsertRequest.fromJson(
      (jsonDecode(jsonEncode(request.toJson())) as Map<String, Object?>)
        ..remove('expected_updated_at'),
    );
    final current = _catalog.byId(placeId);
    if (current == null) throw _error('PUT', 404, 'PLACE_NOT_FOUND', placeId);
    if (current.state == AdminPlaceState.archived) {
      throw _error('PUT', 409, 'PLACE_ARCHIVED', placeId);
    }
    if (!current.updatedAt.isAtSameMomentAs(request.expectedUpdatedAt)) {
      throw _error('PUT', 409, 'PLACE_CHANGED', placeId);
    }
    _validate(body, placeId);
    final hoursChanged =
        _json(current.openingHours?.toJson()) !=
            _json(body.openingHours?.toJson()) ||
        _json([for (final e in current.hoursExceptions) e.toJson()]) !=
            _json([for (final e in body.hoursExceptions) e.toJson()]) ||
        _json(current.access?.toJson()) != _json(body.access?.toJson());
    final place = _build(
      body,
      placeId: placeId,
      state: current.state,
      checkedAt: hoursChanged || body.confirmChecked
          ? _catalog.today
          : current.checkedAt,
      archivedAt: current.archivedAt,
      createdBy: current.createdBy,
      createdAt: current.createdAt,
      updatedBy: _staff(),
      updatedAt: _catalog.now,
    );
    _catalog.save(place);
    return place;
  }

  AdminPlaceResponse _build(
    AdminPlaceUpsertRequest body, {
    required String placeId,
    required AdminPlaceState state,
    required String? checkedAt,
    required DateTime? archivedAt,
    required AdminPlaceStaffRef? createdBy,
    required DateTime createdAt,
    required AdminPlaceStaffRef updatedBy,
    required DateTime updatedAt,
  }) {
    final districtId = body.districtId ?? _deriveDistrict(body.point);
    final place = AdminPlaceResponse(
      placeId: placeId,
      state: state,
      city: FakePlaceCatalog.almaty,
      district: CatalogItem(
        id: districtId,
        name: districtId.replaceFirst('district-', ''),
      ),
      kind: body.kind,
      subtype: body.subtype,
      names: body.names,
      shortDescription: body.shortDescription,
      description: body.description,
      address: body.address,
      point: body.point,
      openingHours: body.openingHours,
      hoursExceptions: body.hoursExceptions,
      access: body.access,
      howToGet: body.howToGet,
      tips: body.tips,
      photos: [
        for (final photo in body.photos)
          AdminPlacePhoto(
            image: MediaImage(
              mediaId: photo.mediaId,
              url: 'https://media.example.test/${photo.mediaId}.jpg',
              altText: photo.altText.ru,
              width: 1280,
              height: 960,
            ),
            altText: photo.altText,
          ),
      ],
      categories: [
        for (final id in body.categoryIds)
          CatalogItem(
            id: id,
            name: FakePlaceReferenceRemoteDataSource.categoryNames.firstWhere(
              (name) =>
                  FakePlaceReferenceRemoteDataSource.categoryId(name) == id,
            ),
          ),
      ],
      checkedAt: checkedAt,
      notChecked90Days: false,
      upcomingEventsCount: 0,
      archivedAt: archivedAt,
      createdBy: createdBy,
      updatedBy: updatedBy,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
    return _catalog.withFlag(place);
  }

  /// The district of the point: the fake takes one by the position.
  String _deriveDistrict(GeoPoint point) {
    const names = FakePlaceReferenceRemoteDataSource.districtNames;
    final index = (point.lat * 1000).floor().abs() % names.length;
    return FakePlaceReferenceRemoteDataSource.districtId(names[index]);
  }

  void _validate(AdminPlaceUpsertRequest body, String placeId) {
    String name(String value) => value.trim();
    if (name(body.names.ru).isEmpty ||
        name(body.names.kk).isEmpty ||
        name(body.names.en).isEmpty ||
        body.address.trim().length < 3) {
      throw _error('POST', 422, 'VALIDATION_ERROR', placeId);
    }
    final venue = body.kind == AdminPlaceKind.venue;
    if (venue
        ? body.openingHours == null || body.access != null
        : body.access == null || body.openingHours != null) {
      throw _error('POST', 422, 'PLACE_KIND_FIELDS_INVALID', placeId);
    }
    if (venue && !_hoursValid(body)) {
      throw _error('POST', 422, 'PLACE_HOURS_INVALID', placeId);
    }
    final districtIds = {
      for (final name in FakePlaceReferenceRemoteDataSource.districtNames)
        FakePlaceReferenceRemoteDataSource.districtId(name),
    };
    final categoryIds = {
      for (final name in FakePlaceReferenceRemoteDataSource.categoryNames)
        FakePlaceReferenceRemoteDataSource.categoryId(name),
    };
    if (body.cityId != FakePlaceCatalog.cityId ||
        (body.districtId != null && !districtIds.contains(body.districtId)) ||
        body.categoryIds.any((id) => !categoryIds.contains(id))) {
      throw _error('POST', 422, 'CATALOG_ITEM_INVALID', placeId);
    }
    final ownMedia = {
      for (final photo in _catalog.byId(placeId)?.photos ?? <AdminPlacePhoto>[])
        photo.image.mediaId,
    };
    if (body.photos.length > 10 ||
        body.photos.any(
          (photo) =>
              !_catalog.knowsMedia(photo.mediaId) &&
              !ownMedia.contains(photo.mediaId),
        )) {
      throw _error('POST', 422, 'PLACE_PHOTO_INVALID', placeId);
    }
    final missingAlt = body.photos.any(
      (photo) =>
          photo.altText.ru.trim().isEmpty ||
          (photo.altText.kk ?? '').trim().isEmpty ||
          (photo.altText.en ?? '').trim().isEmpty,
    );
    if (missingAlt) {
      throw _error('POST', 422, 'PLACE_PHOTO_ALT_TEXT_REQUIRED', placeId);
    }
  }

  bool _hoursValid(AdminPlaceUpsertRequest body) {
    final hours = body.openingHours;
    if (hours == null) return false;
    bool good(List<AdminPlaceInterval> list) =>
        list.every((i) => i.opens != i.closes);
    final week = [
      hours.monday,
      hours.tuesday,
      hours.wednesday,
      hours.thursday,
      hours.friday,
      hours.saturday,
      hours.sunday,
    ];
    if (!week.every(good) || week.every((day) => day.isEmpty)) return false;
    final dates = <String>{};
    for (final exception in body.hoursExceptions) {
      if (!dates.add(exception.date)) return false;
      if (!exception.isClosed &&
          (exception.intervals.isEmpty || !good(exception.intervals))) {
        return false;
      }
    }
    return true;
  }

  AdminPlaceStaffRef _staff() {
    final staff = _session?.currentStaff;
    return staff == null
        ? _fallbackStaff
        : AdminPlaceStaffRef(
            userId: staff.userId,
            displayName: staff.displayName,
          );
  }

  static String _json(Object? value) => jsonEncode(value);

  Future<void> _wait(String operation) async {
    await FakeCallControl.instance.enter(operation);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

  DioException _error(String method, int status, String code, String placeId) =>
      fakeAdminApiError(
        path: placeId.isEmpty ? _path : '$_path/$placeId',
        method: method,
        statusCode: status,
        errorCode: code,
      );
}
