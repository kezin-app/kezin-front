import 'package:core/core.dart';

/// Analytics of the profile use cases. Anonymous and aggregated: never a
/// user identifier, a name, a phone or a case id (project rule 3; BRQ-13
/// R7, R14).
final class GetUserProfileUseCaseEvent extends AnalyticsEvent {
  const GetUserProfileUseCaseEvent({required super.name, super.properties});

  factory GetUserProfileUseCaseEvent.success({
    Map<String, dynamic>? properties,
  }) => GetUserProfileUseCaseEvent(
    name: 'admin_get_user_profile_usecase_success',
    properties: properties,
  );

  factory GetUserProfileUseCaseEvent.failure({
    required Map<String, dynamic> properties,
  }) => GetUserProfileUseCaseEvent(
    name: 'admin_get_user_profile_usecase_failure',
    properties: properties,
  );
}
