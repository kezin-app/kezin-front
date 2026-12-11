import 'package:client_events/src/common/event_view/domain/entities/event_catalog_place.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_image.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_map_point.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_place_hours.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';

/// The Draft's values as the event page widgets take them: the editor
/// shows the event the way its page will.

/// The Event Location on the map; null without a point.
EventMapPoint? previewLocation(EventDraft draft) {
  final location = draft.location;
  final latitude = location?.latitude;
  final longitude = location?.longitude;
  if (location == null || latitude == null || longitude == null) return null;
  return EventMapPoint(
    address: location.address,
    latitude: latitude,
    longitude: longitude,
  );
}

/// The Meeting Point on the map: at its own point when it has one, at the
/// Event Location otherwise (the editor takes it as a text); null without a
/// text or without any point.
EventMapPoint? previewMeetingPoint(EventDraft draft) {
  final meeting = draft.meetingPoint;
  if (meeting == null || meeting.address.trim().isEmpty) return null;
  final latitude = meeting.latitude ?? draft.location?.latitude;
  final longitude = meeting.longitude ?? draft.location?.longitude;
  if (latitude == null || longitude == null) return null;
  return EventMapPoint(
    address: meeting.address.trim(),
    latitude: latitude,
    longitude: longitude,
    note: meeting.note.trim().isEmpty ? null : meeting.note.trim(),
  );
}

/// The catalog place card: the name the Draft keeps, with the kind, cover
/// and hours of [place] once the catalog answered for the same place.
EventCatalogPlace? previewPlace(EventDraft draft, PlaceSummary? place) {
  final location = draft.location;
  final name = location?.placeName;
  if (location?.placeId == null || name == null) return null;
  if (place == null || place.id != location?.placeId) {
    return EventCatalogPlace(name: name);
  }
  final cover = place.coverUrl;
  final hours = place.hours;
  return EventCatalogPlace(
    name: place.name,
    kindLabel: place.kindLabel,
    upcomingEvents: place.upcomingEvents,
    cover: cover == null
        ? null
        : EventImage(url: cover, altText: place.coverAlt ?? place.name),
    hours: hours == null
        ? null
        : EventPlaceHours(
            isClosed: hours.isClosed,
            intervals: [
              for (final interval in hours.intervals)
                EventHoursInterval(
                  opens: interval.opens,
                  closes: interval.closes,
                ),
            ],
            accessNote: hours.note,
            checkedAt: DateTime.tryParse(place.checkedAt ?? ''),
          ),
  );
}

/// The photos of the Draft with the shared description as their alt text.
List<EventImage> previewPhotos(EventDraft draft) => [
  for (final photo in draft.photos)
    EventImage(
      url: photo.url,
      mediaId: photo.mediaId,
      altText: draft.photoAltText.isEmpty ? null : draft.photoAltText,
    ),
];
