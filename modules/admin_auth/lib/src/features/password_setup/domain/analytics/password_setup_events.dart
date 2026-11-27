import 'package:core/core.dart';

final class PasswordSetupUseCaseEvent extends AnalyticsEvent {
  const PasswordSetupUseCaseEvent({required super.name, super.properties});

  factory PasswordSetupUseCaseEvent.success() =>
      const PasswordSetupUseCaseEvent(
        name: 'staff_password_setup_usecase_success',
      );

  factory PasswordSetupUseCaseEvent.failure({
    required Map<String, dynamic> properties,
  }) => PasswordSetupUseCaseEvent(
    name: 'staff_password_setup_usecase_failure',
    properties: properties,
  );
}
