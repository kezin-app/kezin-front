import 'package:core/core.dart';

/// Analytics of the event use cases. Anonymous and aggregated: no staff,
/// event or user identifiers (project rule 3).
final class EventUseCaseEvent extends AnalyticsEvent {
  const EventUseCaseEvent({required super.name, super.properties});

  factory EventUseCaseEvent.success(
    String useCase, {
    Map<String, dynamic>? properties,
  }) => EventUseCaseEvent(
    name: 'admin_event_${useCase}_usecase_success',
    properties: properties,
  );

  factory EventUseCaseEvent.failure(
    String useCase, {
    required Map<String, dynamic> properties,
  }) => EventUseCaseEvent(
    name: 'admin_event_${useCase}_usecase_failure',
    properties: properties,
  );
}
