import 'package:core/core.dart';

/// Failures only, with type and source: never a mode value of a person
/// (BRQ-14 anonymous analytics).
final class FeedModeUseCaseEvent extends AnalyticsEvent {
  const FeedModeUseCaseEvent({required super.name, super.properties});

  factory FeedModeUseCaseEvent.failure(String operation, Failure failure) =>
      FeedModeUseCaseEvent(
        name: 'feed_mode_usecase_failure',
        properties: {
          'operation': operation,
          AnalyticsPropertyKeys.failureType: failure.details?.type.name,
          AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
          AnalyticsPropertyKeys.failureSource: failure.source,
        },
      );
}
