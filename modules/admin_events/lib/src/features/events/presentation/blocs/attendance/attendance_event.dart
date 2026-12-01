part of 'attendance_bloc.dart';

sealed class AttendanceEvent extends Equatable {
  const AttendanceEvent();

  @override
  List<Object?> get props => const [];
}

/// The tab was opened: read the attendance of the event, once.
final class AttendanceStartedEvent extends AttendanceEvent {
  const AttendanceStartedEvent(this.eventId);

  final String eventId;

  @override
  List<Object?> get props => [eventId];
}

/// Read the attendance again.
final class AttendanceRefreshedEvent extends AttendanceEvent {
  const AttendanceRefreshedEvent();
}

/// A saved correction answered with the updated tab: show it at once; the
/// screen then reads the server again.
final class AttendanceReplacedEvent extends AttendanceEvent {
  const AttendanceReplacedEvent(this.attendance);

  final EventAttendance attendance;

  @override
  List<Object?> get props => [attendance];
}
