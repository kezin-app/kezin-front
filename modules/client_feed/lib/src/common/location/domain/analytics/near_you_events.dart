import 'package:core/core.dart';

/// Failures only, with type and source: never a position or a district
/// (BRQ-14 R8, anonymous analytics).
final class NearYouUseCaseEvent extends AnalyticsEvent {
  const NearYouUseCaseEvent({required super.name, super.properties});

  factory NearYouUseCaseEvent.failure(String operation, Failure failure) =>
      NearYouUseCaseEvent(
        name: 'near_you_${operation}_failure',
        properties: {
          AnalyticsPropertyKeys.failureType: failure.details?.type.name,
          AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
          AnalyticsPropertyKeys.failureSource: failure.source,
        },
      );
}
