part of 'participation_bloc.dart';

/// The action of the viewer that is running.
enum ParticipationAction {
  join,
  joinWaitlist,
  cancelRequest,
  leaveWaitlist,
  leave,
  confirm,
}

@freezed
sealed class ParticipationState with _$ParticipationState {
  const factory ParticipationState({
    /// The viewer's own participation; null until it is read (and for a
    /// guest).
    MyParticipation? mine,
    @Default(false) bool loaded,

    /// The action in flight; its button shows the loading state.
    ParticipationAction? running,

    /// The last refusal or failure; [failureSerial] changes with each one so
    /// the same failure shows again.
    Failure? failure,
    @Default(0) int failureSerial,

    /// The action [failure] belongs to, so "Retry" can repeat it.
    ParticipationAction? failedAction,

    /// Counts the successful actions (and the ones that found the state
    /// moved on): the page reloads when it changes.
    @Default(0) int changes,

    /// Counts the joins that ask for the confirmation right away (A9).
    @Default(0) int confirmPrompts,

    /// Counts the times the server asked for the private gender.
    @Default(0) int genderRequests,

    /// The gender question belongs to the waitlist join, not the join.
    @Default(false) bool genderForWaitlist,
    String? categoryId,
    String? eventType,
  }) = _ParticipationState;
}
