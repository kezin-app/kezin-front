part of 'staff_alert_read_bloc.dart';

final class StaffAlertReadState extends Equatable {
  const StaffAlertReadState({
    this.status = const StateStatus.initial(),
    this.alertId,
    this.read,
  });

  final StateStatus status;

  /// The alert the last call was about: the one whose button shows the
  /// loading state while the call runs.
  final String? alertId;

  /// What the last successful call returned.
  final StaffAlert? read;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, alertId, read];
}
