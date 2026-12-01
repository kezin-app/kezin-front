import 'dart:async';

import 'package:core/core.dart';

/// Analytics of the use cases of the metrics section. Anonymous and
/// aggregated: no staff identifiers, no event identifiers, only counts and
/// the kind of failure (project rule 3).
final class AdminAnalyticsUseCaseEvent extends AnalyticsEvent {
  const AdminAnalyticsUseCaseEvent({required super.name, super.properties});

  factory AdminAnalyticsUseCaseEvent.success(
    String useCase, {
    Map<String, dynamic>? properties,
  }) => AdminAnalyticsUseCaseEvent(
    name: 'admin_analytics_${useCase}_usecase_success',
    properties: properties,
  );

  factory AdminAnalyticsUseCaseEvent.failure(
    String useCase, {
    required Map<String, dynamic> properties,
  }) => AdminAnalyticsUseCaseEvent(
    name: 'admin_analytics_${useCase}_usecase_failure',
    properties: properties,
  );

  /// Tracks the result of [useCase] without waiting for it.
  static void track(
    String useCase,
    Failure? failure, {
    Map<String, dynamic>? properties,
  }) {
    unawaited(
      Analytics.track(
        failure == null
            ? AdminAnalyticsUseCaseEvent.success(
                useCase,
                properties: properties,
              )
            : AdminAnalyticsUseCaseEvent.failure(
                useCase,
                properties: {
                  AnalyticsPropertyKeys.failureType: failure.details?.type.name,
                  AnalyticsPropertyKeys.failureSource: failure.source,
                },
              ),
      ),
    );
  }
}
