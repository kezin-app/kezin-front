part of 'private_invite_bloc.dart';

@freezed
sealed class PrivateInviteEvent with _$PrivateInviteEvent {
  /// Reads the restricted view (also the retry of a failed read).
  const factory PrivateInviteEvent.started() = PrivateInviteStarted;

  /// "Join" of a signed-in user: opens the link and then the event page.
  const factory PrivateInviteEvent.joinPressed() = PrivateInviteJoinPressed;
}
