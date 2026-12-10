import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_places/common/data/fakes/fake_place_response_x.dart';
import 'package:flutter/foundation.dart';

/// The seeded catalog the fake place servers share until the places backend
/// exists: one list of places that the list, the form and the photos read and
/// write, so what one screen saves the other shows. It plays the server for
/// what the contract says the server computes: `not_checked_90_days` from the
/// confirmation date at read time (BRQ-13 S6 step 2; D-13), the
/// confirmation date moving to today, and the last change.
class FakePlaceCatalog {
  FakePlaceCatalog() : this.withClock(DateTime.now);

  @visibleForTesting
  FakePlaceCatalog.withClock(this._now) : _places = _seed(_now().toUtc());

  final DateTime Function() _now;
  List<AdminPlaceResponse> _places;
  final Set<String> _media = {};

  /// The catalog city the seeded places belong to.
  static const cityId = '00000000-0000-4000-8000-0000000000c1';
  static const almaty = CatalogItem(id: cityId, name: 'Almaty');

  /// Every place, in the order they were added.
  List<AdminPlaceResponse> get all => List.unmodifiable(_places);

  /// The current time in UTC, as the fake servers read it.
  DateTime get now => _now().toUtc();

  AdminPlaceResponse? byId(String placeId) {
    for (final place in _places) {
      if (place.placeId == placeId) return place;
    }
    return null;
  }

  /// Replaces the place with the same id, or adds a new one.
  void save(AdminPlaceResponse place) {
    final index = _places.indexWhere((p) => p.placeId == place.placeId);
    _places = [..._places];
    if (index < 0) {
      _places.add(place);
    } else {
      _places[index] = place;
    }
  }

  /// Empties the catalog, for a test of the empty list.
  @visibleForTesting
  void removeAll() => _places = [];

  /// Registers an uploaded photo so a place may use it.
  void registerMedia(String mediaId) => _media.add(mediaId);

  /// Whether [mediaId] is an uploaded photo.
  bool knowsMedia(String mediaId) => _media.contains(mediaId);

  /// Today in Asia/Almaty (UTC+5) as `YYYY-MM-DD`.
  String get today => _date(now.add(const Duration(hours: 5)));

  /// Whether a confirmation date is missing or older than 90 days, counted
  /// by the server at read time (BRQ-13 S6 step 2).
  bool notChecked90Days(String? checkedAt) {
    if (checkedAt == null) return true;
    final date = DateTime.tryParse(checkedAt);
    if (date == null) return true;
    final todayDate = DateTime.parse(today);
    return todayDate.difference(date).inDays > 90;
  }

  /// [place] with the flag the server would compute now.
  AdminPlaceResponse withFlag(AdminPlaceResponse place) =>
      place.copyWith(notChecked90Days: notChecked90Days(place.checkedAt));

  static String _date(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';

  static List<AdminPlaceResponse> _seed(DateTime now) {
    String ago(int days) =>
        _date(now.add(const Duration(hours: 5)).subtract(Duration(days: days)));
    final weekly = _weeklyHours();
    return [
      _place(
        now,
        id: 'place-1',
        kind: AdminPlaceKind.nature,
        subtype: AdminPlaceSubtype.lake,
        names: const (
          'Большое Алматинское озеро',
          'Үлкен Алматы көлі',
          'Big Almaty Lake',
        ),
        district: 'Almalinsky',
        address: 'Big Almaty Lake, Almaty',
        checkedAt: ago(20),
        updatedDaysAgo: 20,
      ),
      _place(
        now,
        id: 'place-2',
        kind: AdminPlaceKind.nature,
        subtype: AdminPlaceSubtype.park,
        names: const ('Парк Кок-Тобе', 'Көктөбе паркі', 'Kok-Tobe Park'),
        district: 'Medeusky',
        address: 'Kok-Tobe hill, Almaty',
        checkedAt: ago(120),
        updatedDaysAgo: 120,
      ),
      _place(
        now,
        id: 'place-3',
        kind: AdminPlaceKind.nature,
        subtype: AdminPlaceSubtype.trail,
        names: const ('Тропа Медеу', 'Медеу соқпағы', 'Medeu Trail'),
        district: 'Medeusky',
        address: 'Medeu, Almaty',
        checkedAt: null,
        updatedDaysAgo: 8,
      ),
      _place(
        now,
        id: 'place-4',
        kind: AdminPlaceKind.venue,
        subtype: AdminPlaceSubtype.cafe,
        names: const ('Кафе «Тары»', '«Тары» кафесі', 'Tary Cafe'),
        district: 'Bostandyksky',
        address: 'Dostyk Ave 120, Almaty',
        checkedAt: ago(10),
        updatedDaysAgo: 10,
        hours: weekly,
      ),
      _place(
        now,
        id: 'place-5',
        kind: AdminPlaceKind.venue,
        subtype: AdminPlaceSubtype.anticafe,
        names: const ('Антикафе «Лофт»', '«Лофт» антикафесі', 'Loft Anticafe'),
        district: 'Almalinsky',
        address: 'Zhibek Zholy 50, Almaty',
        checkedAt: ago(95),
        updatedDaysAgo: 95,
        hours: weekly,
      ),
      _place(
        now,
        id: 'place-6',
        kind: AdminPlaceKind.venue,
        subtype: AdminPlaceSubtype.sportsHall,
        names: const (
          'Спортзал «Арена»',
          '«Арена» спорт залы',
          'Arena Sports Hall',
        ),
        district: 'Auezovsky',
        address: 'Raimbek Ave 212, Almaty',
        checkedAt: ago(200),
        updatedDaysAgo: 30,
        hours: weekly,
        archived: true,
      ),
      _place(
        now,
        id: 'place-7',
        kind: AdminPlaceKind.venue,
        subtype: AdminPlaceSubtype.studio,
        names: const ('Студия «Свет»', '«Жарық» студиясы', 'Light Studio'),
        district: 'Zhetysusky',
        address: 'Tole Bi 301, Almaty',
        checkedAt: ago(45),
        updatedDaysAgo: 45,
        hours: weekly,
      ),
      _place(
        now,
        id: 'place-8',
        kind: AdminPlaceKind.nature,
        subtype: AdminPlaceSubtype.park,
        names: const ('Парк Панфилова', 'Панфилов паркі', 'Panfilov Park'),
        district: 'Almalinsky',
        address: 'Panfilov Park, Almaty',
        checkedAt: ago(5),
        updatedDaysAgo: 5,
      ),
    ];
  }

  static AdminPlaceWeeklyHours _weeklyHours() {
    const day = [AdminPlaceInterval(opens: '10:00', closes: '22:00')];
    return const AdminPlaceWeeklyHours(
      monday: day,
      tuesday: day,
      wednesday: day,
      thursday: day,
      friday: day,
      saturday: day,
      sunday: day,
    );
  }

  static AdminPlaceResponse _place(
    DateTime now, {
    required String id,
    required AdminPlaceKind kind,
    required AdminPlaceSubtype subtype,
    required (String, String, String) names,
    required String district,
    required String address,
    required String? checkedAt,
    required int updatedDaysAgo,
    AdminPlaceWeeklyHours? hours,
    bool archived = false,
  }) {
    final updatedAt = now.subtract(Duration(days: updatedDaysAgo));
    final flagged = _flag(now, checkedAt);
    return AdminPlaceResponse(
      placeId: id,
      state: archived ? AdminPlaceState.archived : AdminPlaceState.active,
      city: almaty,
      district: CatalogItem(id: 'district-$district', name: district),
      kind: kind,
      subtype: subtype,
      names: AdminPlaceNames(ru: names.$1, kk: names.$2, en: names.$3),
      shortDescription: null,
      description: null,
      address: address,
      point: const GeoPoint(lat: 43.238949, lng: 76.889709),
      openingHours: kind == AdminPlaceKind.venue ? hours : null,
      hoursExceptions: const [],
      access: kind == AdminPlaceKind.nature
          ? const AdminPlaceAccess(
              seasonText: null,
              seasonStart: null,
              seasonEnd: null,
              entryText: null,
              passRequired: false,
            )
          : null,
      howToGet: null,
      tips: null,
      photos: const [],
      categories: const [],
      checkedAt: checkedAt,
      notChecked90Days: flagged,
      upcomingEventsCount: 0,
      archivedAt: archived ? updatedAt : null,
      createdBy: const AdminPlaceStaffRef(
        userId: 'fake-staff-admin',
        displayName: 'Admin',
      ),
      updatedBy: const AdminPlaceStaffRef(
        userId: 'fake-staff-admin',
        displayName: 'Admin',
      ),
      createdAt: now.subtract(Duration(days: updatedDaysAgo + 30)),
      updatedAt: updatedAt,
    );
  }

  static bool _flag(DateTime now, String? checkedAt) {
    if (checkedAt == null) return true;
    final today = DateTime.parse(_date(now.add(const Duration(hours: 5))));
    return today.difference(DateTime.parse(checkedAt)).inDays > 90;
  }
}
