import 'package:core/core.dart';

/// Analytics of the stop-word use cases. Anonymous and aggregated: no staff
/// or term identifiers and never the term itself (project rule 3).
final class StopWordUseCaseEvent extends AnalyticsEvent {
  const StopWordUseCaseEvent({required super.name, super.properties});

  factory StopWordUseCaseEvent.success(
    String useCase, {
    Map<String, dynamic>? properties,
  }) => StopWordUseCaseEvent(
    name: 'admin_stop_word_${useCase}_usecase_success',
    properties: properties,
  );

  factory StopWordUseCaseEvent.failure(
    String useCase, {
    required Map<String, dynamic> properties,
  }) => StopWordUseCaseEvent(
    name: 'admin_stop_word_${useCase}_usecase_failure',
    properties: properties,
  );
}
