import 'package:client_plans/src/common/plans/data/api/kezin_plans_api.dart'
    as api;
import 'package:client_plans/src/features/my_events/domain/entities/saved_event.dart';

extension SavedEventMapper on api.EventViewerCard {
  SavedEvent toSavedEvent() => SavedEvent(
    eventId: eventId,
    title: title,
    state: state.value,
    startAt: startAt,
    endAt: endAt,
    location: locationLabel,
    seatsLeft: seatsLeft,
    isFull: isFull,
    coverUrl: cover?.url,
    coverAlt: cover?.altText,
    going: viewer.participationStatus?.value == 'going',
  );
}
