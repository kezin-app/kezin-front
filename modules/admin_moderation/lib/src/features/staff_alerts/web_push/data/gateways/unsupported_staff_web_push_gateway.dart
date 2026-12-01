import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/entities/web_push_permission.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/gateways/staff_web_push_gateway.dart';

/// The gateway off the web (and in tests): no browser, no push.
class UnsupportedStaffWebPushGateway implements StaffWebPushGateway {
  const UnsupportedStaffWebPushGateway();

  @override
  Future<WebPushPermission> permission() async => WebPushPermission.unsupported;

  @override
  Future<WebPushPermission> requestPermission() async =>
      WebPushPermission.unsupported;

  @override
  Future<String?> token() async => null;

  @override
  Future<void> deleteToken() async {}

  @override
  Future<bool> wasPromptShown() async => true;

  @override
  Future<void> markPromptShown() async {}
}
