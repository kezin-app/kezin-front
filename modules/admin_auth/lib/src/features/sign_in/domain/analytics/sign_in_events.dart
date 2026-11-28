import 'package:core/core.dart';

final class SignInUseCaseEvent extends AnalyticsEvent {
  const SignInUseCaseEvent({required super.name, super.properties});

  factory SignInUseCaseEvent.success({Map<String, dynamic>? properties}) =>
      SignInUseCaseEvent(
        name: 'staff_sign_in_usecase_success',
        properties: properties,
      );

  factory SignInUseCaseEvent.failure({
    required Map<String, dynamic> properties,
  }) => SignInUseCaseEvent(
    name: 'staff_sign_in_usecase_failure',
    properties: properties,
  );
}
