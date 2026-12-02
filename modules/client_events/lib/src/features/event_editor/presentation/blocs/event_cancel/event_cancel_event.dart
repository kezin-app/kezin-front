part of 'event_cancel_bloc.dart';

@freezed
sealed class EventCancelEvent with _$EventCancelEvent {
  const factory EventCancelEvent.submitted({
    required CancelReason reason,
    @Default('') String text,
  }) = _Submitted;
}
