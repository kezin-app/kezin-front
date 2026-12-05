part of 'event_calendar_bloc.dart';

@freezed
sealed class EventCalendarEvent with _$EventCalendarEvent {
  /// "Add to calendar" was tapped.
  const factory EventCalendarEvent.pressed({
    required EventPageDetail event,
    required String languageCode,
  }) = EventCalendarPressed;
}
