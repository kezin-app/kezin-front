import 'package:core/core.dart';

/// Analytics of the user search use case. Anonymous and aggregated: never
/// the search text, a phone, a user or an event identifier (project rule 3;
/// BRQ-13 R7, R14).
final class SearchUsersUseCaseEvent extends AnalyticsEvent {
  const SearchUsersUseCaseEvent({required super.name, super.properties});

  factory SearchUsersUseCaseEvent.success({
    Map<String, dynamic>? properties,
  }) => SearchUsersUseCaseEvent(
    name: 'admin_search_users_usecase_success',
    properties: properties,
  );

  factory SearchUsersUseCaseEvent.failure({
    required Map<String, dynamic> properties,
  }) => SearchUsersUseCaseEvent(
    name: 'admin_search_users_usecase_failure',
    properties: properties,
  );
}
