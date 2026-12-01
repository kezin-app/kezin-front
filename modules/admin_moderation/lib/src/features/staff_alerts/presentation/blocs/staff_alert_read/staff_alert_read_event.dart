part of 'staff_alert_read_bloc.dart';

sealed class StaffAlertReadEvent extends Equatable {
  const StaffAlertReadEvent();

  @override
  List<Object?> get props => const [];
}

final class StaffAlertOpenedEvent extends StaffAlertReadEvent {
  const StaffAlertOpenedEvent(this.alertId);

  final String alertId;

  @override
  List<Object?> get props => [alertId];
}
