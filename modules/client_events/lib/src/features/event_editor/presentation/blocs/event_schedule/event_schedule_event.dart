part of 'event_schedule_bloc.dart';

@freezed
sealed class EventScheduleEvent with _$EventScheduleEvent {
  /// One change of the «Когда» sheet: it opened on the Draft's instants, a
  /// date was typed or picked, a time was set.
  const factory EventScheduleEvent.changed(EventScheduleChange change) =
      _Changed;
}
