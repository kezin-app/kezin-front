part of 'event_save_bloc.dart';

@freezed
sealed class EventSaveState with _$EventSaveState {
  const factory EventSaveState({
    @Default(false) bool isSaved,

    /// A save or removal is in flight.
    @Default(false) bool busy,
    Failure? failure,

    /// Changes with each failure so the same failure shows again.
    @Default(0) int failureSerial,
  }) = _EventSaveState;
}
