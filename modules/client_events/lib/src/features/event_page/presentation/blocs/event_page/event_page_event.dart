part of 'event_page_bloc.dart';

@freezed
sealed class EventPageEvent with _$EventPageEvent {
  /// The page opened.
  const factory EventPageEvent.started() = EventPageStarted;

  /// Retry after a failure the person may recover from.
  const factory EventPageEvent.retried() = EventPageRetried;

  /// The viewer's participation changed: read the event again without
  /// leaving the page (counts, seats, the viewer's state). A failure keeps
  /// what is shown.
  const factory EventPageEvent.refreshed() = EventPageRefreshed;
}
