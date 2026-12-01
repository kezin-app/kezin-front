import 'package:core/core.dart';

/// Analytics of the attendance use cases. Anonymous and aggregated: no
/// staff, event or user identifiers, no reasons (project rule 3).
final class AttendanceUseCaseEvent extends AnalyticsEvent {
  const AttendanceUseCaseEvent({required super.name, super.properties});

  factory AttendanceUseCaseEvent.success(
    String useCase, {
    Map<String, dynamic>? properties,
  }) => AttendanceUseCaseEvent(
    name: 'admin_attendance_${useCase}_usecase_success',
    properties: properties,
  );

  factory AttendanceUseCaseEvent.failure(
    String useCase, {
    required Map<String, dynamic> properties,
  }) => AttendanceUseCaseEvent(
    name: 'admin_attendance_${useCase}_usecase_failure',
    properties: properties,
  );
}
