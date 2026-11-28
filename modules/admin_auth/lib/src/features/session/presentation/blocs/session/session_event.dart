part of 'session_bloc.dart';

@Freezed(copyWith: false)
sealed class SessionEvent with _$SessionEvent {
  /// Reads the current session (on start, after sign-in).
  const factory SessionEvent.checkRequested() = SessionCheckRequestedEvent;

  const factory SessionEvent.signOutRequested() = SessionSignOutRequestedEvent;
}
