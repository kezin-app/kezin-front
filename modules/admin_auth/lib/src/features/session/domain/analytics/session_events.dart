import 'package:core/core.dart';

final class GetCurrentSessionUseCaseEvent extends AnalyticsEvent {
  const GetCurrentSessionUseCaseEvent({required super.name, super.properties});

  factory GetCurrentSessionUseCaseEvent.success({
    Map<String, dynamic>? properties,
  }) => GetCurrentSessionUseCaseEvent(
    name: 'get_current_session_usecase_success',
    properties: properties,
  );

  factory GetCurrentSessionUseCaseEvent.failure({
    required Map<String, dynamic> properties,
  }) => GetCurrentSessionUseCaseEvent(
    name: 'get_current_session_usecase_failure',
    properties: properties,
  );
}

final class SignOutUseCaseEvent extends AnalyticsEvent {
  const SignOutUseCaseEvent({required super.name, super.properties});

  factory SignOutUseCaseEvent.success({Map<String, dynamic>? properties}) =>
      SignOutUseCaseEvent(
        name: 'sign_out_usecase_success',
        properties: properties,
      );

  factory SignOutUseCaseEvent.failure({
    required Map<String, dynamic> properties,
  }) => SignOutUseCaseEvent(
    name: 'sign_out_usecase_failure',
    properties: properties,
  );
}
