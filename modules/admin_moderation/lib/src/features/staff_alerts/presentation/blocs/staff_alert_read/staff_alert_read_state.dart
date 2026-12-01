part of 'staff_alert_read_bloc.dart';

final class StaffAlertReadState extends Equatable {
  const StaffAlertReadState({
    this.status = const StateStatus.initial(),
    this.read,
  });

  final StateStatus status;

  /// What the last successful call returned.
  final StaffAlert? read;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, read];
}
