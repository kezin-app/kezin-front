import 'package:core/core.dart';

/// Analytics of the queue use case. Anonymous and aggregated: no staff or
/// case identifiers (project rule 3).
final class GetQueueUseCaseEvent extends AnalyticsEvent {
  const GetQueueUseCaseEvent({required super.name, super.properties});

  factory GetQueueUseCaseEvent.success({Map<String, dynamic>? properties}) =>
      GetQueueUseCaseEvent(
        name: 'admin_queue_usecase_success',
        properties: properties,
      );

  factory GetQueueUseCaseEvent.failure({
    required Map<String, dynamic> properties,
  }) => GetQueueUseCaseEvent(
    name: 'admin_queue_usecase_failure',
    properties: properties,
  );
}

/// Analytics of registering a case by hand. Anonymous and aggregated: no
/// staff, reporter or case identifiers, no e-mail address (project rule 3).
final class RegisterCaseUseCaseEvent extends AnalyticsEvent {
  const RegisterCaseUseCaseEvent({required super.name, super.properties});

  factory RegisterCaseUseCaseEvent.success({
    Map<String, dynamic>? properties,
  }) => RegisterCaseUseCaseEvent(
    name: 'admin_register_case_usecase_success',
    properties: properties,
  );

  factory RegisterCaseUseCaseEvent.failure({
    required Map<String, dynamic> properties,
  }) => RegisterCaseUseCaseEvent(
    name: 'admin_register_case_usecase_failure',
    properties: properties,
  );
}
