part of 'attendance_count_bloc.dart';

@freezed
sealed class AttendanceCountEvent with _$AttendanceCountEvent {
  /// The Organizer area opened.
  const factory AttendanceCountEvent.started() = AttendanceCountStarted;
}
