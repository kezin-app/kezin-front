part of 'private_link_bloc.dart';

/// The action of the Organizer that is running.
enum PrivateLinkAction { create, saveLimits, regenerate, revoke }

@freezed
sealed class PrivateLinkState with _$PrivateLinkState {
  const factory PrivateLinkState({
    @Default(true) bool loading,

    /// The active link; null when there is none.
    PrivateLink? link,

    /// The read of the link failed.
    Failure? loadFailure,

    /// The action in flight; its button shows the loading state.
    PrivateLinkAction? running,

    /// The last refusal of an action; [failureSerial] changes with each one
    /// so the same failure shows again.
    Failure? failure,
    @Default(0) int failureSerial,

    /// Counts the successful actions, so the screen can say what happened.
    @Default(0) int doneSerial,
    PrivateLinkAction? done,
  }) = _PrivateLinkState;
}
