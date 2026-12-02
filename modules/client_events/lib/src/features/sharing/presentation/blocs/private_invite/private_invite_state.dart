part of 'private_invite_bloc.dart';

@freezed
sealed class PrivateInviteState with _$PrivateInviteState {
  const factory PrivateInviteState({
    @Default(true) bool loading,
    PrivateLinkPreview? preview,

    /// The link no longer works (A3, AC5): no event data is shown.
    @Default(false) bool invalid,

    /// The read failed for another reason (offline, server).
    Failure? loadFailure,

    /// "Join" is running.
    @Default(false) bool joining,

    /// The event to open once the link was accepted.
    String? openEventId,

    /// The link of a cancelled event, found when joining.
    @Default(false) bool cancelledOnJoin,
    Failure? joinFailure,
    @Default(0) int joinFailureSerial,
  }) = _PrivateInviteState;
}
