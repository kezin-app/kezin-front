part of 'staff_alerts_badge_bloc.dart';

sealed class StaffAlertsBadgeEvent extends Equatable {
  const StaffAlertsBadgeEvent();

  @override
  List<Object?> get props => const [];
}

/// Ask the server for the unread count (on navigation and at an interval).
final class StaffAlertsBadgeRefreshedEvent extends StaffAlertsBadgeEvent {
  const StaffAlertsBadgeRefreshedEvent();
}
