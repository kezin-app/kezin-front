part of 'attendance_count_bloc.dart';

@freezed
sealed class AttendanceCountState with _$AttendanceCountState {
  const factory AttendanceCountState({
    /// Set only when the counters were read.
    AttendanceCount? count,
  }) = _AttendanceCountState;
}
