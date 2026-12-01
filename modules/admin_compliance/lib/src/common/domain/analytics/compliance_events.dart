import 'dart:async';

import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Analytics of the compliance use cases. Anonymous and aggregated: no staff,
/// object, case or entry identifiers, no names, reasons or texts (project
/// rule 3).
final class ComplianceUseCaseEvent extends AnalyticsEvent {
  const ComplianceUseCaseEvent({required super.name, super.properties});

  factory ComplianceUseCaseEvent.success(
    String useCase, {
    Map<String, dynamic>? properties,
  }) => ComplianceUseCaseEvent(
    name: 'admin_compliance_${useCase}_usecase_success',
    properties: properties,
  );

  factory ComplianceUseCaseEvent.failure(
    String useCase, {
    required Map<String, dynamic> properties,
  }) => ComplianceUseCaseEvent(
    name: 'admin_compliance_${useCase}_usecase_failure',
    properties: properties,
  );
}

/// Tracks the outcome of [useCase] and returns [result] unchanged.
Either<Failure, T> trackComplianceResult<T>(
  String useCase,
  Either<Failure, T> result, {
  Map<String, dynamic>? properties,
}) {
  unawaited(
    Analytics.track(
      result.fold(
        (failure) => ComplianceUseCaseEvent.failure(
          useCase,
          properties: {
            AnalyticsPropertyKeys.failureType: failure.details?.type.name,
            AnalyticsPropertyKeys.failureSource: failure.source,
          },
        ),
        (_) => ComplianceUseCaseEvent.success(useCase, properties: properties),
      ),
    ),
  );
  return result;
}
