import 'package:client_events/src/features/event_editor/data/api/event_places/kezin_event_places_api.dart'
    as api;
import 'package:client_events/src/features/event_editor/domain/entities/address_suggestion.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_details.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';

PlaceInterval _interval(api.TimeInterval value) =>
    PlaceInterval(opens: value.opens, closes: value.closes);

extension on api.DayHours {
  PlaceDayHours toEntity() => PlaceDayHours(
    isClosed: isClosed,
    intervals: intervals.map(_interval).toList(),
    note: note,
  );
}

extension on api.AccessRule {
  PlaceAccess toEntity() => PlaceAccess(
    seasonText: seasonText,
    entryText: entryText,
    passRequired: passRequired,
  );
}

PlaceSummary _summary({
  required String id,
  required String name,
  required String kind,
  required api.Address address,
  String? kindLabel,
  api.CatalogItem? district,
  api.MediaImage? cover,
  String? shortDescription,
  api.DayHours? hours,
  api.AccessRule? access,
  String? availability,
  String? checkedAt,
  int? upcoming,
}) => PlaceSummary(
  id: id,
  name: name,
  isNature: kind == 'nature',
  kindLabel: kindLabel,
  district: district?.name,
  addressText: address.text,
  latitude: address.point.lat.toDouble(),
  longitude: address.point.lng.toDouble(),
  coverUrl: cover?.url,
  coverAlt: cover?.altText,
  shortDescription: shortDescription,
  hours: hours?.toEntity(),
  access: access?.toEntity(),
  availability: availability,
  checkedAt: checkedAt,
  upcomingEvents: upcoming ?? 0,
);

extension PlaceCardMapper on api.PlaceCard {
  PlaceSummary toEntity() => _summary(
    id: placeId,
    name: name,
    kind: kind,
    address: address,
    kindLabel: kindLabel,
    district: district,
    cover: cover,
    shortDescription: shortDescription,
    hours: hoursOnDate,
    access: access,
    availability: availability,
    checkedAt: checkedAt,
    upcoming: upcomingEventsCount,
  );
}

extension PlaceDetailMapper on api.PlaceDetail {
  PlaceDetails toEntity() {
    final weekly = weeklyHours;
    final days = [
      weekly?.monday,
      weekly?.tuesday,
      weekly?.wednesday,
      weekly?.thursday,
      weekly?.friday,
      weekly?.saturday,
      weekly?.sunday,
    ];
    return PlaceDetails(
      summary: _summary(
        id: placeId,
        name: name,
        kind: kind,
        address: address,
        kindLabel: kindLabel,
        district: district,
        cover: cover,
        shortDescription: shortDescription,
        hours: hoursOnDate,
        access: access,
        availability: availability,
        checkedAt: checkedAt,
        upcoming: upcomingEventsCount,
      ),
      photos: [
        for (final photo in photos ?? const <api.MediaImage>[])
          PlacePhoto(url: photo.url, altText: photo.altText),
      ],
      description: description,
      weeklyHours: {
        for (final (index, intervals) in days.indexed)
          if (intervals != null && intervals.isNotEmpty)
            index + 1: intervals.map(_interval).toList(),
      },
      howToGet: howToGet,
      tips: tips,
    );
  }
}

extension GeoAddressMapper on api.GeoAddressResult {
  AddressSuggestion toEntity() => AddressSuggestion(
    label: label,
    text: address.text,
    latitude: address.point.lat.toDouble(),
    longitude: address.point.lng.toDouble(),
  );
}
