part of 'blocked_users_bloc.dart';

@freezed
sealed class BlockedUsersEvent with _$BlockedUsersEvent {
  const factory BlockedUsersEvent.started() = BlockedUsersStarted;

  const factory BlockedUsersEvent.unblocked(String userId) =
      BlockedUsersUnblocked;

  /// The failure was shown; it is cleared.
  const factory BlockedUsersEvent.noticeShown() = BlockedUsersNoticeShown;
}
