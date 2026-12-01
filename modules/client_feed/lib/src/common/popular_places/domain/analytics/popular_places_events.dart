import 'package:core/core.dart';

/// Failures only, with type and source: never a city (BRQ-14 anonymous
/// analytics).
final class PopularPlacesUseCaseEvent extends AnalyticsEvent {
  const PopularPlacesUseCaseEvent({required super.name, super.properties});

  factory PopularPlacesUseCaseEvent.failure(Failure failure) =>
      PopularPlacesUseCaseEvent(
        name: 'popular_places_usecase_failure',
        properties: {
          AnalyticsPropertyKeys.failureType: failure.details?.type.name,
          AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
          AnalyticsPropertyKeys.failureSource: failure.source,
        },
      );
}
