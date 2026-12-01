part of 'staff_web_push_bloc.dart';

sealed class StaffWebPushEvent extends Equatable {
  const StaffWebPushEvent();

  @override
  List<Object?> get props => const [];
}

/// The shell opened after sign-in: read the permission and register.
final class StaffWebPushStartedEvent extends StaffWebPushEvent {
  const StaffWebPushStartedEvent();
}

/// "Allow notifications" (the explanation or the alerts notice).
final class StaffWebPushAllowedEvent extends StaffWebPushEvent {
  const StaffWebPushAllowedEvent();
}

/// "Not now" on the explanation.
final class StaffWebPushDismissedEvent extends StaffWebPushEvent {
  const StaffWebPushDismissedEvent();
}

/// The staff member chose to sign out: unregister this browser's token.
final class StaffWebPushSignedOutEvent extends StaffWebPushEvent {
  const StaffWebPushSignedOutEvent();
}
