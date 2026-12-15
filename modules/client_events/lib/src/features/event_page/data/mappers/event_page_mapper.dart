import 'package:client_events/src/common/event_view/domain/entities/event_catalog_place.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_image.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_map_point.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_organizer_info.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_place_hours.dart';
import 'package:client_events/src/features/event_page/data/api/kezin_event_page_api.dart'
    as api;
import 'package:client_events/src/features/event_page/domain/entities/event_author_action.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_cost_outside.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_lifecycle.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_skill_level.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_viewer.dart';

extension EventDetailResponseMapper on api.EventDetailResponse {
  EventPageDetail toEntity() {
    final organizer = this.organizer;
    return EventPageDetail(
      eventId: eventId,
      title: title,
      state: EventLifecycle.fromKey(state),
      description: description,
      categoryName: category?.name,
      languages: languages ?? const [],
      photos: [
        for (final photo in photos ?? const <api.MediaImage>[])
          photo.toEntity(),
      ],
      startAt: startAt,
      endAt: endAt,
      cityName: location?.city?.name,
      districtName: location?.district?.name,
      location: location?.address.toEntity(),
      meetingPoint: meetingPoint?.address.toEntity(note: meetingPoint?.note),
      place: location?.place?.toEntity(),
      capacity: capacity,
      joinedCount: joinedCount,
      isFull: isFull ?? false,
      waitlistOpen: joinPolicy == 'open',
      restrictionLabel: restriction?.label,
      skillLevel: EventSkillLevel.fromKey(attributes?.skillLevel),
      equipment: attributes?.equipment,
      costOutside: attributes?.costOutside?.toEntity(),
      // A deleted organizer has no name to show.
      organizer: organizer == null || (organizer.person.isDeleted ?? false)
          ? null
          : organizer.toEntity(),
      cancelReasonLabel: cancellation?.reasonLabel,
      cancelReasonText: cancellation?.reasonText,
      returnReason: returnReason,
      authorActions: [
        for (final action in availableActions ?? const <String>[])
          ?EventAuthorAction.fromWire(action),
      ],
      viewer: viewer?.toEntity(),
      categoryId: category?.id,
      eventType: type,
      audience: audience,
    );
  }
}

extension on api.EventViewerState {
  EventViewer toEntity() => EventViewer(
    isSaved: isSaved ?? false,
    joinAvailability: JoinAvailability.fromKey(joinAvailability),
    participationStatus: participationStatus,
    waitlistPosition: waitlistPosition,
  );
}

extension on api.Address {
  EventMapPoint toEntity({String? note}) => EventMapPoint(
    address: text,
    latitude: point.lat.toDouble(),
    longitude: point.lng.toDouble(),
    note: note,
  );
}

extension on api.MediaImage {
  EventImage toEntity() =>
      EventImage(url: url, altText: altText, mediaId: mediaId);
}

extension on api.EventCostOutside {
  EventCostOutside toEntity() =>
      EventCostOutside(amountKzt: amountKzt, covers: covers, howPaid: howPaid);
}

extension on api.EventOrganizer {
  EventOrganizerInfo toEntity() => EventOrganizerInfo(
    userId: person.userId,
    name: person.displayName,
    avatar: person.avatar?.toEntity(),
    isCommercial: isCommercial ?? false,
    eventsCreated: eventsCreated ?? 0,
    eventsAttended: eventsAttended ?? 0,
    attendanceRatePercent: attendanceRatePercent,
    isDeleted: person.isDeleted ?? false,
  );
}

extension on api.EventPlaceCard {
  EventCatalogPlace toEntity() => EventCatalogPlace(
    name: name,
    kindLabel: kindLabel,
    cover: cover?.toEntity(),
    hours: hours?.toEntity(),
  );
}

extension on api.EventPlaceHours {
  EventPlaceHours toEntity() => EventPlaceHours(
    date: DateTime.tryParse(date),
    isClosed: isClosed,
    intervals: [
      for (final interval in intervals ?? const <api.EventTimeInterval>[])
        EventHoursInterval(opens: interval.opens, closes: interval.closes),
    ],
    accessNote: accessNote,
    checkedAt: _parseDate(checkedAt),
  );
}

DateTime? _parseDate(String? value) =>
    value == null ? null : DateTime.tryParse(value);
