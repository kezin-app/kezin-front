import 'package:admin_events/src/features/events/domain/entities/event_attendance.dart';
import 'package:core/core.dart';

abstract interface class AttendanceRepository {
  /// `admin_attendances_get_event_attendance`.
  FutureEither<EventAttendance> get(String eventId);

  /// `admin_attendances_create_correction`: answers with the updated tab.
  FutureEither<EventAttendance> createCorrection(
    AttendanceCorrectionRequest request,
  );
}
