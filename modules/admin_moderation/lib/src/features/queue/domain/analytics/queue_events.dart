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
