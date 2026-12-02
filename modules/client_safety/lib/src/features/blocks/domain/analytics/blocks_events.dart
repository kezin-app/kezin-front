import 'package:core/core.dart';

/// Failures only, with type and source: never a person (BRQ-14 anonymous
/// analytics).
final class BlocksUseCaseEvent extends AnalyticsEvent {
  const BlocksUseCaseEvent({required super.name, super.properties});

  factory BlocksUseCaseEvent.failure(String operation, Failure failure) =>
      BlocksUseCaseEvent(
        name: 'blocks_${operation}_failure',
        properties: {
          AnalyticsPropertyKeys.failureType: failure.details?.type.name,
          AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
          AnalyticsPropertyKeys.failureSource: failure.source,
        },
      );
}
