import 'package:core/core.dart';

/// Analytics of the case use cases. Anonymous and aggregated: no staff,
/// reporter or case identifiers (project rule 3).
final class CaseUseCaseEvent extends AnalyticsEvent {
  const CaseUseCaseEvent({required super.name, super.properties});

  factory CaseUseCaseEvent.success(
    String useCase, {
    Map<String, dynamic>? properties,
  }) => CaseUseCaseEvent(
    name: 'admin_case_${useCase}_usecase_success',
    properties: properties,
  );

  factory CaseUseCaseEvent.failure(
    String useCase, {
    required Map<String, dynamic> properties,
  }) => CaseUseCaseEvent(
    name: 'admin_case_${useCase}_usecase_failure',
    properties: properties,
  );
}
