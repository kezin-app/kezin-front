import 'package:client_events/src/common/event_view/domain/entities/event_image.dart';
import 'package:client_events/src/features/event_editor/data/api/event_places/kezin_event_places_api.dart'
    as api;
import 'package:client_events/src/features/event_editor/domain/entities/place_event.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_events_page.dart';

extension EventViewerCardPageMapper on api.EventViewerCardPage {
  PlaceEventsPage toEntity() => PlaceEventsPage(
    events: [for (final card in items) card.toEntity()],
    page: pagination.page,
    hasNext: pagination.hasNext,
    total: pagination.totalItems,
  );
}

extension on api.PlaceEventCardResponse {
  PlaceEvent toEntity() {
    final organizer = this.organizer;
    final restriction = restrictionLabel;
    return PlaceEvent(
      eventId: eventId,
      title: title,
      startAt: startAt,
      cover: cover?.toEntity(),
      categoryName: category?.name,
      locationLabel: locationLabel,
      restrictionLabel: restriction == null || restriction.isEmpty
          ? null
          : restriction,
      capacity: capacity,
      joinedCount: joinedCount,
      isFull: isFull ?? false,
      // A deleted organizer has no name to show.
      organizer: organizer == null || (organizer.person.isDeleted ?? false)
          ? null
          : organizer.toEntity(),
      viewerStatus: _viewerStatus(viewer),
      waitlistPosition: viewer?.waitlistPosition,
      isSaved: viewer?.isSaved ?? false,
    );
  }
}

PlaceEventViewerStatus _viewerStatus(api.EventCardViewer? viewer) =>
    switch (viewer?.participationStatus) {
      'going' => PlaceEventViewerStatus.going,
      'pending' => PlaceEventViewerStatus.pending,
      _ when viewer?.waitlistPosition != null =>
        PlaceEventViewerStatus.waitlisted,
      _ => PlaceEventViewerStatus.none,
    };

extension on api.MediaImage {
  EventImage toEntity() =>
      EventImage(url: url, altText: altText, mediaId: mediaId);
}

extension on api.EventOrganizer {
  PlaceEventOrganizer toEntity() => PlaceEventOrganizer(
    userId: person.userId,
    name: person.displayName,
    avatar: person.avatar?.toEntity(),
    isCommercial: isCommercial ?? false,
    eventsCreated: eventsCreated ?? 0,
    attendanceRatePercent: attendanceRatePercent,
  );
}
