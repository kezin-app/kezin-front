import 'package:core/core.dart';

/// Failures only, with type and source: never a city, an interest or an
/// event value (BRQ-14 anonymous analytics). Feed views are counted by Story
/// 103.10.
final class LoadFeedUseCaseEvent extends AnalyticsEvent {
  const LoadFeedUseCaseEvent({required super.name, super.properties});

  factory LoadFeedUseCaseEvent.failure(Failure failure) => LoadFeedUseCaseEvent(
    name: 'feed_load_usecase_failure',
    properties: {
      AnalyticsPropertyKeys.failureType: failure.details?.type.name,
      AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
      AnalyticsPropertyKeys.failureSource: failure.source,
    },
  );
}
