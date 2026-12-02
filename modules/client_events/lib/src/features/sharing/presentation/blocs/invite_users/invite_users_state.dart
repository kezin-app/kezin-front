part of 'invite_users_bloc.dart';

@freezed
sealed class InviteUsersState with _$InviteUsersState {
  const factory InviteUsersState({
    InvitationQuota? quota,
    Failure? quotaFailure,
    @Default('') String query,
    @Default(<InvitationCandidate>[]) List<InvitationCandidate> candidates,
    @Default(false) bool searching,
    Failure? searchFailure,

    /// The ticked people, in the order they were ticked.
    @Default(<String>[]) List<String> selected,
    @Default(false) bool sending,

    /// Counts the sent batches, so the screen confirms each one.
    @Default(0) int sentSerial,
    Failure? failure,
    @Default(0) int failureSerial,

    /// Counts the taps on a person once the daily limit is reached.
    @Default(0) int limitSerial,
  }) = _InviteUsersState;
}
