import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_places/src/common/data/mappers/place_enum_mapper.dart';
import 'package:admin_places/src/common/domain/entities/place_enums.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_catalog.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_details.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_draft.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_hours.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_text.dart';

extension PlaceTextApiX on api.AdminPlaceText? {
  PlaceText toEntity() {
    final text = this;
    if (text == null) return PlaceText.empty;
    return PlaceText(ru: text.ru, kk: text.kk ?? '', en: text.en ?? '');
  }
}

extension PlaceTextEntityX on PlaceText {
  /// Null when no language has text.
  api.AdminPlaceText? toApi() {
    final text = trimmed;
    if (text.isEmpty) return null;
    return api.AdminPlaceText(
      ru: text.ru,
      kk: text.kk.isEmpty ? null : text.kk,
      en: text.en.isEmpty ? null : text.en,
    );
  }
}

extension PlaceIntervalApiX on api.AdminPlaceInterval {
  PlaceInterval toEntity() => PlaceInterval(opens: opens, closes: closes);
}

extension PlaceIntervalEntityX on PlaceInterval {
  api.AdminPlaceInterval toApi() =>
      api.AdminPlaceInterval(opens: opens, closes: closes);
}

extension PlaceWeeklyHoursApiX on api.AdminPlaceWeeklyHours {
  PlaceHours toEntity() => PlaceHours(
    days: {
      PlaceWeekday.monday: [for (final i in monday) i.toEntity()],
      PlaceWeekday.tuesday: [for (final i in tuesday) i.toEntity()],
      PlaceWeekday.wednesday: [for (final i in wednesday) i.toEntity()],
      PlaceWeekday.thursday: [for (final i in thursday) i.toEntity()],
      PlaceWeekday.friday: [for (final i in friday) i.toEntity()],
      PlaceWeekday.saturday: [for (final i in saturday) i.toEntity()],
      PlaceWeekday.sunday: [for (final i in sunday) i.toEntity()],
    },
  );
}

extension PlaceHoursEntityX on PlaceHours {
  api.AdminPlaceWeeklyHours toApi() {
    List<api.AdminPlaceInterval> of(PlaceWeekday day) => [
      for (final interval in this.of(day)) interval.toApi(),
    ];
    return api.AdminPlaceWeeklyHours(
      monday: of(PlaceWeekday.monday),
      tuesday: of(PlaceWeekday.tuesday),
      wednesday: of(PlaceWeekday.wednesday),
      thursday: of(PlaceWeekday.thursday),
      friday: of(PlaceWeekday.friday),
      saturday: of(PlaceWeekday.saturday),
      sunday: of(PlaceWeekday.sunday),
    );
  }
}

extension PlaceHoursExceptionApiX on api.AdminPlaceHoursException {
  PlaceHoursException toEntity() => PlaceHoursException(
    date: date,
    isClosed: isClosed,
    intervals: [for (final interval in intervals) interval.toEntity()],
    note: note.toEntity(),
  );
}

extension PlaceHoursExceptionEntityX on PlaceHoursException {
  api.AdminPlaceHoursException toApi() => api.AdminPlaceHoursException(
    date: date,
    isClosed: isClosed,
    intervals: [
      if (!isClosed)
        for (final interval in intervals) interval.toApi(),
    ],
    note: note.toApi(),
  );
}

extension PlaceAccessApiX on api.AdminPlaceAccess {
  PlaceAccess toEntity() => PlaceAccess(
    seasonText: seasonText.toEntity(),
    seasonStart: seasonStart,
    seasonEnd: seasonEnd,
    entryText: entryText.toEntity(),
    passRequired: passRequired,
  );
}

extension PlaceAccessEntityX on PlaceAccess {
  api.AdminPlaceAccess toApi() => api.AdminPlaceAccess(
    seasonText: seasonText.toApi(),
    seasonStart: seasonStart,
    seasonEnd: seasonEnd,
    entryText: entryText.toApi(),
    passRequired: passRequired,
  );
}

extension PlacePhotoApiX on api.AdminPlacePhoto {
  PlacePhoto toEntity() => PlacePhoto(
    mediaId: image.mediaId,
    imageUrl: image.url,
    altText: PlaceText(
      ru: altText.ru,
      kk: altText.kk ?? '',
      en: altText.en ?? '',
    ),
  );
}

extension PlacePhotoEntityX on PlacePhoto {
  api.AdminPlacePhotoInput toApi() => api.AdminPlacePhotoInput(
    mediaId: mediaId,
    altText: api.AdminPlaceAltText(
      ru: altText.ru.trim(),
      kk: altText.kk.trim().isEmpty ? null : altText.kk.trim(),
      en: altText.en.trim().isEmpty ? null : altText.en.trim(),
    ),
  );
}

extension PlaceDraftEntityX on PlaceDraft {
  api.AdminPlaceUpsertRequest toApi() => api.AdminPlaceUpsertRequest(
    cityId: cityId,
    districtId: districtId,
    kind: kind.toApi(),
    subtype: subtype.toApi(),
    names: api.AdminPlaceNames(
      ru: nameRu.trim(),
      kk: nameKk.trim(),
      en: nameEn.trim(),
    ),
    shortDescription: shortDescription.toApi(),
    description: description.toApi(),
    address: address.trim(),
    point: api.GeoPoint(lat: latitude ?? 0, lng: longitude ?? 0),
    openingHours: kind == PlaceKind.venue ? hours?.toApi() : null,
    hoursExceptions: [
      if (kind == PlaceKind.venue)
        for (final exception in hoursExceptions) exception.toApi(),
    ],
    access: kind == PlaceKind.nature ? access?.toApi() : null,
    howToGet: howToGet.toApi(),
    tips: tips.toApi(),
    photos: [for (final photo in photos) photo.toApi()],
    categoryIds: categoryIds,
    confirmChecked: confirmChecked,
  );

  /// The full replacement of a place last changed at [expectedUpdatedAt].
  api.AdminPlaceUpdateRequest toUpdateApi(DateTime expectedUpdatedAt) {
    final body = toApi();
    return api.AdminPlaceUpdateRequest(
      cityId: body.cityId,
      districtId: body.districtId,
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
      photos: body.photos,
      categoryIds: body.categoryIds,
      confirmChecked: body.confirmChecked,
      expectedUpdatedAt: expectedUpdatedAt,
    );
  }
}

extension PlaceResponseApiX on api.AdminPlaceResponse {
  PlaceDetails toEntity() => PlaceDetails(
    placeId: placeId,
    updatedAt: updatedAt,
    state: state.toEntity(),
    checkedAt: checkedAt,
    notChecked90Days: notChecked90Days,
    upcomingEventsCount: upcomingEventsCount,
    draft: PlaceDraft(
      cityId: city.id,
      districtId: district?.id,
      kind: kind.toEntity(),
      subtype: subtype.toEntity(),
      nameRu: names.ru,
      nameKk: names.kk,
      nameEn: names.en,
      shortDescription: shortDescription.toEntity(),
      description: description.toEntity(),
      address: address,
      latitude: point.lat.toDouble(),
      longitude: point.lng.toDouble(),
      hours: openingHours?.toEntity(),
      hoursExceptions: [for (final e in hoursExceptions) e.toEntity()],
      access: access?.toEntity(),
      howToGet: howToGet.toEntity(),
      tips: tips.toEntity(),
      photos: [for (final photo in photos) photo.toEntity()],
      categoryIds: [for (final category in categories) category.id],
    ),
  );
}

extension PlaceCatalogItemApiX on api.CatalogItem {
  PlaceCatalogItem toEntity() => PlaceCatalogItem(id: id, name: name);
}
