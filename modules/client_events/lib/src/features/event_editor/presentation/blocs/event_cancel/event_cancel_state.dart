part of 'event_cancel_bloc.dart';

@freezed
sealed class EventCancelState with _$EventCancelState {
  const factory EventCancelState({
    @Default(StateStatus.initial()) StateStatus status,
    EventCancelResult? result,
  }) = _EventCancelState;
}
