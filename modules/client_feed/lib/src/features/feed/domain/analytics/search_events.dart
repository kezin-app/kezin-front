import 'package:core/core.dart';

/// Failures only, with type and source: never a query, a city or a filter
/// (BRQ-14 anonymous analytics).
final class SearchUseCaseEvent extends AnalyticsEvent {
  const SearchUseCaseEvent({required super.name, super.properties});

  factory SearchUseCaseEvent.failure(Failure failure) => SearchUseCaseEvent(
    name: 'feed_search_usecase_failure',
    properties: {
      AnalyticsPropertyKeys.failureType: failure.details?.type.name,
      AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
      AnalyticsPropertyKeys.failureSource: failure.source,
    },
  );
}
