import 'package:core/core.dart';

final class StaffSessionUseCaseEvent extends AnalyticsEvent {
  const StaffSessionUseCaseEvent({required super.name, super.properties});

  factory StaffSessionUseCaseEvent.restored({
    required Map<String, dynamic> properties,
  }) => StaffSessionUseCaseEvent(
    name: 'restore_staff_session_usecase_result',
    properties: properties,
  );

  factory StaffSessionUseCaseEvent.renewed({
    required Map<String, dynamic> properties,
  }) => StaffSessionUseCaseEvent(
    name: 'renew_staff_session_usecase_result',
    properties: properties,
  );

  factory StaffSessionUseCaseEvent.signedOut() =>
      const StaffSessionUseCaseEvent(name: 'sign_out_staff_usecase_success');
}
