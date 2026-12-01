import 'package:core/core.dart';

/// Failures only, with type and source: never an event id or a title
/// (BRQ-14 anonymous analytics). Page views are counted by Story 103.10.
final class GetEventPageUseCaseEvent extends AnalyticsEvent {
  const GetEventPageUseCaseEvent({required super.name, super.properties});

  factory GetEventPageUseCaseEvent.failure(Failure failure) =>
      GetEventPageUseCaseEvent(
        name: 'event_page_get_usecase_failure',
        properties: {
          AnalyticsPropertyKeys.failureType: failure.details?.type.name,
          AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
          AnalyticsPropertyKeys.failureSource: failure.source,
        },
      );
}
