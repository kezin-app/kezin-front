part of 'staff_session_bloc.dart';

sealed class StaffSessionEvent extends Equatable {
  const StaffSessionEvent();

  /// Checks the session: on start (startup refresh) and after a sign-in.
  const factory StaffSessionEvent.checkRequested() =
      StaffSessionCheckRequestedEvent;

  /// The staff member confirmed Sign out.
  const factory StaffSessionEvent.signOutRequested() =
      StaffSessionSignOutRequestedEvent;

  @override
  List<Object?> get props => const [];
}

final class StaffSessionCheckRequestedEvent extends StaffSessionEvent {
  const StaffSessionCheckRequestedEvent();
}

final class StaffSessionSignOutRequestedEvent extends StaffSessionEvent {
  const StaffSessionSignOutRequestedEvent();
}

/// The server ended the open session while the shell worked.
final class _StaffSessionEndedEvent extends StaffSessionEvent {
  const _StaffSessionEndedEvent(this.reason);

  final StaffSessionEndReason reason;

  @override
  List<Object?> get props => [reason];
}
