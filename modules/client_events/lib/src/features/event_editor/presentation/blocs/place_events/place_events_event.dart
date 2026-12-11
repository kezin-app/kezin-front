part of 'place_events_bloc.dart';

@freezed
sealed class PlaceEventsEvent with _$PlaceEventsEvent {
  /// Asks for the next page of events, at first for page 1.
  const factory PlaceEventsEvent.requested() = PlaceEventsRequested;

  /// The Save toggle of the card of [eventId] asked for [saved].
  const factory PlaceEventsEvent.saveToggled(
    String eventId, {
    required bool saved,
  }) = PlaceEventsSaveToggled;
}
