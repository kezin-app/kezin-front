import 'package:admin_places/src/common/domain/entities/place_enums.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_hours.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_text.dart';
import 'package:equatable/equatable.dart';

/// A place in the catalog as the form edits it (`AdminPlaceUpsertRequest`).
/// There is no field for paid placement, promotion or ranking (BRQ-04 R13,
/// BRQ-13 S6 step 4).
class PlaceDraft extends Equatable {
  const PlaceDraft({
    required this.cityId,
    required this.kind,
    required this.subtype,
    required this.nameRu,
    required this.nameKk,
    required this.nameEn,
    required this.address,
    this.districtId,
    this.shortDescription = PlaceText.empty,
    this.description = PlaceText.empty,
    this.latitude,
    this.longitude,
    this.hours,
    this.hoursExceptions = const [],
    this.access,
    this.howToGet = PlaceText.empty,
    this.tips = PlaceText.empty,
    this.photos = const [],
    this.categoryIds = const [],
    this.confirmChecked = false,
  });

  final String cityId;

  /// Null: the server derives the district from the point (Q-DISTRICT).
  final String? districtId;
  final PlaceKind kind;
  final PlaceSubtype subtype;
  final String nameRu;
  final String nameKk;
  final String nameEn;
  final PlaceText shortDescription;
  final PlaceText description;
  final String address;
  final double? latitude;
  final double? longitude;

  /// The weekly hours: required for a venue, null for a nature place.
  final PlaceHours? hours;
  final List<PlaceHoursException> hoursExceptions;

  /// The access rules: required for a nature place, null for a venue.
  final PlaceAccess? access;
  final PlaceText howToGet;
  final PlaceText tips;

  /// The photos in order; the first is the cover (Story 205.3).
  final List<PlacePhoto> photos;
  final List<String> categoryIds;

  /// Moves the confirmation date to today although nothing in the hours or
  /// the access rules changed (D-13).
  final bool confirmChecked;

  bool get hasPoint => latitude != null && longitude != null;

  PlaceDraft copyWith({bool? confirmChecked, List<PlacePhoto>? photos}) =>
      PlaceDraft(
        cityId: cityId,
        districtId: districtId,
        kind: kind,
        subtype: subtype,
        nameRu: nameRu,
        nameKk: nameKk,
        nameEn: nameEn,
        shortDescription: shortDescription,
        description: description,
        address: address,
        latitude: latitude,
        longitude: longitude,
        hours: hours,
        hoursExceptions: hoursExceptions,
        access: access,
        howToGet: howToGet,
        tips: tips,
        photos: photos ?? this.photos,
        categoryIds: categoryIds,
        confirmChecked: confirmChecked ?? this.confirmChecked,
      );

  @override
  List<Object?> get props => [
    cityId,
    districtId,
    kind,
    subtype,
    nameRu,
    nameKk,
    nameEn,
    shortDescription,
    description,
    address,
    latitude,
    longitude,
    hours,
    hoursExceptions,
    access,
    howToGet,
    tips,
    photos,
    categoryIds,
    confirmChecked,
  ];
}

/// A photo of a place: the uploaded media and its alt text in three
/// languages (Story 205.3).
class PlacePhoto extends Equatable {
  const PlacePhoto({
    required this.mediaId,
    this.imageUrl,
    this.altText = PlaceText.empty,
  });

  final String mediaId;

  /// Where the uploaded image is shown from; null while unknown.
  final String? imageUrl;
  final PlaceText altText;

  @override
  List<Object?> get props => [mediaId, imageUrl, altText];
}
