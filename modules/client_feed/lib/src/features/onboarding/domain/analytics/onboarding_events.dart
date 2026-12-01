import 'package:core/core.dart';

/// Failures only, with type and source: never a city or an interest (BRQ-14
/// anonymous analytics, BRQ-01 R2).
final class OnboardingUseCaseEvent extends AnalyticsEvent {
  const OnboardingUseCaseEvent({required super.name, super.properties});

  factory OnboardingUseCaseEvent.failure(String operation, Failure failure) =>
      OnboardingUseCaseEvent(
        name: 'onboarding_${operation}_failure',
        properties: {
          AnalyticsPropertyKeys.failureType: failure.details?.type.name,
          AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
          AnalyticsPropertyKeys.failureSource: failure.source,
        },
      );
}
