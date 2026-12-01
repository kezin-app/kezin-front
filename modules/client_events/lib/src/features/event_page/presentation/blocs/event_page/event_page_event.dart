part of 'event_page_bloc.dart';

@freezed
sealed class EventPageEvent with _$EventPageEvent {
  /// The page opened.
  const factory EventPageEvent.started() = EventPageStarted;

  /// Retry after a failure the person may recover from.
  const factory EventPageEvent.retried() = EventPageRetried;
}
