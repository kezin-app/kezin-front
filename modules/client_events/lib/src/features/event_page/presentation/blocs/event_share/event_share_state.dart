part of 'event_share_bloc.dart';

@freezed
sealed class EventShareState with _$EventShareState {
  const factory EventShareState({
    @Default(false) bool running,

    /// The Private Event has no link; [needsLinkSerial] changes with each
    /// such answer so it shows again.
    ShareNeedsLink? needsLink,
    @Default(0) int needsLinkSerial,
    Failure? failure,
    @Default(0) int failureSerial,
  }) = _EventShareState;
}
