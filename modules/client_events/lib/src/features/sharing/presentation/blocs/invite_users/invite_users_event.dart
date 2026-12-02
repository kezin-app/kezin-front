part of 'invite_users_bloc.dart';

@freezed
sealed class InviteUsersEvent with _$InviteUsersEvent {
  /// The screen opened: reads the quota and the cooldown.
  const factory InviteUsersEvent.started() = InviteUsersStarted;

  /// The text of the search field changed.
  const factory InviteUsersEvent.queryChanged(String query) =
      InviteUsersQueryChanged;

  /// A person was ticked or unticked.
  const factory InviteUsersEvent.toggled(String userId) = InviteUsersToggled;

  const factory InviteUsersEvent.sendPressed() = InviteUsersSendPressed;
}
