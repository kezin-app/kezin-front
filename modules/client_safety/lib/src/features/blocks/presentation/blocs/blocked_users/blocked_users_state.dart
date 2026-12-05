part of 'blocked_users_bloc.dart';

@freezed
sealed class BlockedUsersState with _$BlockedUsersState {
  const factory BlockedUsersState({
    @Default(StateStatus.initial()) StateStatus status,

    /// Retry after a failed load is running: the error stays on screen
    /// with its Retry button loading.
    @Default(false) bool retrying,
    @Default([]) List<BlockedUser> users,

    /// The person whose "Unblock" is running.
    String? unblocking,

    /// The failure of the last "Unblock", shown once.
    Failure? failure,
  }) = _BlockedUsersState;
}
