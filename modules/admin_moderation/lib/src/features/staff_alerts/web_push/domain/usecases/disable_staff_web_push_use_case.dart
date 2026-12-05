import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/entities/web_push_status.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/gateways/staff_web_push_gateway.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/repositories/staff_push_token_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Before the explicit sign-out (BRQ-13 A2, D-35): unregisters this
/// browser's token on the server, then drops it in the browser. Best effort:
/// the server also removes the token when the session is revoked, so a
/// failure never blocks signing out. An idle sign-out does not call this,
/// because the alert should still reach the browser.
@lazySingleton
class DisableStaffWebPushUseCase extends UseCase<WebPushStatus, NoParams> {
  DisableStaffWebPushUseCase(this._gateway, this._repository);

  final StaffWebPushGateway _gateway;
  final StaffPushTokenRepository _repository;

  @override
  FutureEither<WebPushStatus> call(NoParams params) async {
    await _repository.unregister();
    // Best effort: a browser that cannot drop the token is not an error.
    await _gateway.deleteToken();
    return const Right(WebPushStatus.unknown);
  }
}
