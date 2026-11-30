part of 'staff_alerts_bloc.dart';

sealed class StaffAlertsEvent extends Equatable {
  const StaffAlertsEvent();

  @override
  List<Object?> get props => const [];
}

final class StaffAlertsStartedEvent extends StaffAlertsEvent {
  const StaffAlertsStartedEvent();
}

/// Read the current page again (after an alert was opened or a failure).
final class StaffAlertsRefreshedEvent extends StaffAlertsEvent {
  const StaffAlertsRefreshedEvent();
}

final class StaffAlertsPageChangedEvent extends StaffAlertsEvent {
  const StaffAlertsPageChangedEvent(this.page);

  /// 1-based.
  final int page;

  @override
  List<Object?> get props => [page];
}

final class StaffAlertsFilterChangedEvent extends StaffAlertsEvent {
  const StaffAlertsFilterChangedEvent({required this.unreadOnly});

  final bool unreadOnly;

  @override
  List<Object?> get props => [unreadOnly];
}
