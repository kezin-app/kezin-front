import 'package:core/core.dart';

/// Failures only, with type and source: never an event id or a user value
/// (BRQ-14 anonymous analytics).
final class AttendanceUseCaseEvent extends AnalyticsEvent {
  const AttendanceUseCaseEvent({required super.name, super.properties});

  factory AttendanceUseCaseEvent.failure(String operation, Failure failure) =>
      AttendanceUseCaseEvent(
        name: 'attendance_${operation}_usecase_failure',
        properties: {
          AnalyticsPropertyKeys.failureType: failure.details?.type.name,
          AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
          AnalyticsPropertyKeys.failureSource: failure.source,
        },
      );
}
