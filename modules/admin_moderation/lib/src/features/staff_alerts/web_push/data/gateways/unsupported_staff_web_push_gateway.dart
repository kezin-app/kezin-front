import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/entities/web_push_permission.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/gateways/staff_web_push_gateway.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The gateway off the web (and in tests): no browser, no push.
class UnsupportedStaffWebPushGateway implements StaffWebPushGateway {
  const UnsupportedStaffWebPushGateway();

  @override
  FutureEither<WebPushPermission> permission() async =>
      const Right(WebPushPermission.unsupported);

  @override
  FutureEither<WebPushPermission> requestPermission() async =>
      const Right(WebPushPermission.unsupported);

  @override
  FutureEither<String?> token() async => const Right(null);

  @override
  FutureEither<Unit> deleteToken() async => const Right(unit);

  @override
  FutureEither<bool> wasPromptShown() async => const Right(true);

  @override
  FutureEither<Unit> markPromptShown() async => const Right(unit);
}
