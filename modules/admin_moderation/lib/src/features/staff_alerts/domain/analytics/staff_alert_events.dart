import 'package:core/core.dart';

/// Analytics of the staff alert use cases. Anonymous and aggregated: no
/// staff, alert or object identifiers, no titles or bodies (project rule 3).
final class StaffAlertUseCaseEvent extends AnalyticsEvent {
  const StaffAlertUseCaseEvent({required super.name, super.properties});

  factory StaffAlertUseCaseEvent.success(
    String useCase, {
    Map<String, dynamic>? properties,
  }) => StaffAlertUseCaseEvent(
    name: 'admin_staff_alert_${useCase}_usecase_success',
    properties: properties,
  );

  factory StaffAlertUseCaseEvent.failure(
    String useCase, {
    required Map<String, dynamic> properties,
  }) => StaffAlertUseCaseEvent(
    name: 'admin_staff_alert_${useCase}_usecase_failure',
    properties: properties,
  );
}
