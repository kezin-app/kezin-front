import 'package:core/core.dart';

/// Failures only, with type and source: never a report text or a target
/// (BRQ-14 anonymous analytics).
final class ReportsUseCaseEvent extends AnalyticsEvent {
  const ReportsUseCaseEvent({required super.name, super.properties});

  factory ReportsUseCaseEvent.failure(String operation, Failure failure) =>
      ReportsUseCaseEvent(
        name: 'reports_${operation}_failure',
        properties: {
          AnalyticsPropertyKeys.failureType: failure.details?.type.name,
          AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
          AnalyticsPropertyKeys.failureSource: failure.source,
        },
      );
}
