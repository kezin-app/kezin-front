import 'package:core/core.dart';

/// Analytics of the place use cases. Anonymous and aggregated: no staff or
/// place identifiers, no names (project rule 3).
final class PlaceUseCaseEvent extends AnalyticsEvent {
  const PlaceUseCaseEvent({required super.name, super.properties});

  factory PlaceUseCaseEvent.success(
    String useCase, {
    Map<String, dynamic>? properties,
  }) => PlaceUseCaseEvent(
    name: 'admin_places_${useCase}_usecase_success',
    properties: properties,
  );

  factory PlaceUseCaseEvent.failure(
    String useCase, {
    required Map<String, dynamic> properties,
  }) => PlaceUseCaseEvent(
    name: 'admin_places_${useCase}_usecase_failure',
    properties: properties,
  );
}
