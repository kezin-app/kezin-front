part of 'blocked_users_bloc.dart';

@freezed
sealed class BlockedUsersState with _$BlockedUsersState {
  const factory BlockedUsersState({
    @Default(StateStatus.initial()) StateStatus status,
    @Default([]) List<BlockedUser> users,

    /// The person whose "Unblock" is running.
    String? unblocking,

    /// The failure of the last "Unblock", shown once.
    Failure? failure,
  }) = _BlockedUsersState;
}
