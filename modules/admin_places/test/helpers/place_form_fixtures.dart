import 'package:admin_places/src/common/domain/entities/place_enums.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_catalog.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_details.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_draft.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_form_data.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_hours.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_text.dart';

const cityAlmaty = PlaceCatalogItem(id: 'city-almaty', name: 'Almaty');

const placeCatalog = PlaceCatalog(
  cities: [cityAlmaty],
  districts: [
    PlaceCatalogItem(id: 'district-1', name: 'Almalinsky'),
    PlaceCatalogItem(id: 'district-2', name: 'Medeusky'),
  ],
  categories: [
    PlaceCatalogItem(id: 'category-hiking', name: 'Hiking'),
    PlaceCatalogItem(id: 'category-games', name: 'Board games'),
  ],
);

const dailyHours = PlaceHours(
  days: {
    PlaceWeekday.monday: [PlaceInterval(opens: '10:00', closes: '22:00')],
    PlaceWeekday.saturday: [PlaceInterval(opens: '12:00', closes: '23:00')],
  },
);

/// A nature place that passes every rule.
PlaceDraft natureDraft({
  String nameRu = 'Озеро',
  String nameKk = 'Көл',
  String nameEn = 'Lake',
  PlaceText howToGet = PlaceText.empty,
  PlaceAccess access = const PlaceAccess(passRequired: true),
  double? latitude = 43.05,
  double? longitude = 76.98,
  String address = 'Big Almaty Lake, Almaty',
  List<PlacePhoto> photos = const [],
}) => PlaceDraft(
  cityId: cityAlmaty.id,
  kind: PlaceKind.nature,
  subtype: PlaceSubtype.lake,
  nameRu: nameRu,
  nameKk: nameKk,
  nameEn: nameEn,
  address: address,
  latitude: latitude,
  longitude: longitude,
  access: access,
  howToGet: howToGet,
  photos: photos,
  categoryIds: const ['category-hiking'],
);

/// A venue that passes every rule.
PlaceDraft venueDraft({
  PlaceHours? hours = dailyHours,
  List<PlaceHoursException> exceptions = const [],
}) => PlaceDraft(
  cityId: cityAlmaty.id,
  kind: PlaceKind.venue,
  subtype: PlaceSubtype.cafe,
  nameRu: 'Кафе',
  nameKk: 'Кафе',
  nameEn: 'Cafe',
  address: 'Dostyk Ave 120, Almaty',
  latitude: 43.23,
  longitude: 76.95,
  hours: hours,
  hoursExceptions: exceptions,
);

/// When the fixture place was last changed, to the microsecond.
final DateTime placeUpdatedAt = DateTime.utc(2026, 11, 20, 8, 15, 30, 123, 456);

PlaceRevision placeRevision([String id = 'place-1']) =>
    PlaceRevision(placeId: id, updatedAt: placeUpdatedAt);

PlaceDetails placeDetails({
  PlaceDraft? draft,
  String id = 'place-1',
  PlaceState state = PlaceState.active,
  String? checkedAt = '2026-11-20',
  bool flagged = false,
  DateTime? updatedAt,
}) => PlaceDetails(
  placeId: id,
  updatedAt: updatedAt ?? placeUpdatedAt,
  state: state,
  draft: draft ?? natureDraft(),
  checkedAt: checkedAt,
  notChecked90Days: flagged,
  upcomingEventsCount: 0,
);

PlaceFormData formData({
  PlaceDetails? place,
  bool canEdit = true,
}) => PlaceFormData(catalog: placeCatalog, place: place, canEdit: canEdit);

/// Three photos, each with alt text in the three languages.
List<PlacePhoto> threePhotos() => [
  for (var i = 1; i <= 3; i++)
    PlacePhoto(
      mediaId: 'media-$i',
      imageUrl: 'https://media.example.test/media-$i.jpg',
      altText: PlaceText(ru: 'Фото $i', kk: 'Сурет $i', en: 'Photo $i'),
    ),
];
