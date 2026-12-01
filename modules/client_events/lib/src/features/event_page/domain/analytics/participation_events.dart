import 'package:core/core.dart';

/// Failures only, with type and source: never an event id or a user value
/// (BRQ-14 anonymous analytics).
final class ParticipationUseCaseEvent extends AnalyticsEvent {
  const ParticipationUseCaseEvent({required super.name, super.properties});

  factory ParticipationUseCaseEvent.failure(
    String operation,
    Failure failure,
  ) => ParticipationUseCaseEvent(
    name: 'participation_${operation}_usecase_failure',
    properties: {
      AnalyticsPropertyKeys.failureType: failure.details?.type.name,
      AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
      AnalyticsPropertyKeys.failureSource: failure.source,
    },
  );
}
