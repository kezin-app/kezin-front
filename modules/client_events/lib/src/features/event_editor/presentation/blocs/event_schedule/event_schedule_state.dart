part of 'event_schedule_bloc.dart';

@freezed
sealed class EventScheduleState with _$EventScheduleState {
  const factory EventScheduleState({
    @Default(EventSchedule()) EventSchedule schedule,

    /// False until the sheet read the Draft's instants.
    @Default(false) bool ready,
  }) = _EventScheduleState;
}
