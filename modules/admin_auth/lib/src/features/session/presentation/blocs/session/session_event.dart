part of 'session_bloc.dart';

@Freezed(copyWith: false)
sealed class SessionEvent with _$SessionEvent {
  /// Loads the current session (on start, after sign-in, after a 401).
  const factory SessionEvent.checkRequested() = SessionCheckRequestedEvent;

  const factory SessionEvent.signOutRequested() = SessionSignOutRequestedEvent;

  const factory SessionEvent.accessDeniedAcknowledged() =
      SessionAccessDeniedAcknowledgedEvent;
}
