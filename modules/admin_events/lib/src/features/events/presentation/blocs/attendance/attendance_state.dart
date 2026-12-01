part of 'attendance_bloc.dart';

final class AttendanceState extends Equatable {
  const AttendanceState({
    this.status = const StateStatus.initial(),
    this.attendance,
  });

  final StateStatus status;

  /// The tab; it stays while a reload runs or fails.
  final EventAttendance? attendance;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  AttendanceState copyWith({
    StateStatus? status,
    EventAttendance? attendance,
  }) => AttendanceState(
    status: status ?? this.status,
    attendance: attendance ?? this.attendance,
  );

  @override
  List<Object?> get props => [status, attendance];
}
