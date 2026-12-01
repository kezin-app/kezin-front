part of 'attendance_correction_bloc.dart';

final class AttendanceCorrectionState extends Equatable {
  const AttendanceCorrectionState({
    this.status = const StateStatus.initial(),
    this.saved,
  });

  final StateStatus status;

  /// The tab as the server answered after the last saved correction.
  final EventAttendance? saved;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, saved];
}
