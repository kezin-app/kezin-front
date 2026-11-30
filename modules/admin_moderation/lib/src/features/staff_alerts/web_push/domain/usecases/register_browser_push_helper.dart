import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/entities/web_push_status.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/gateways/staff_web_push_gateway.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/repositories/staff_push_token_repository.dart';

/// Gets this browser's token and registers it for the signed-in staff member
/// (a granted permission is required). A missing token or a refused
/// registration is [WebPushStatus.failed]: the alerts list still works.
Future<WebPushStatus> registerBrowserPush(
  StaffWebPushGateway gateway,
  StaffPushTokenRepository repository,
) async {
  final String? token;
  try {
    token = await gateway.token();
  } on Object {
    return WebPushStatus.failed;
  }
  if (token == null || token.trim().isEmpty) return WebPushStatus.failed;
  final result = await repository.register(token.trim());
  return result.fold(
    (failure) => WebPushStatus.failed,
    (_) => WebPushStatus.registered,
  );
}
