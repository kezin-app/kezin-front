part of 'event_calendar_bloc.dart';

@freezed
sealed class EventCalendarState with _$EventCalendarState {
  const factory EventCalendarState({
    @Default(false) bool running,

    /// The last attempt saved the entry.
    @Default(false) bool added,

    /// Grows after each attempt: shows its snackbar.
    @Default(0) int outcomeSerial,
  }) = _EventCalendarState;
}
