import 'package:core/core.dart';

/// Failures only, with type and source: never a filter value (BRQ-14
/// anonymous analytics).
final class FeedFiltersUseCaseEvent extends AnalyticsEvent {
  const FeedFiltersUseCaseEvent({required super.name, super.properties});

  factory FeedFiltersUseCaseEvent.failure(String operation, Failure failure) =>
      FeedFiltersUseCaseEvent(
        name: 'feed_filters_usecase_failure',
        properties: {
          'operation': operation,
          AnalyticsPropertyKeys.failureType: failure.details?.type.name,
          AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
          AnalyticsPropertyKeys.failureSource: failure.source,
        },
      );
}
