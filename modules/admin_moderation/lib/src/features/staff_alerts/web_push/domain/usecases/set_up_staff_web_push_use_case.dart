import 'dart:async';

import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/analytics/web_push_events.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/entities/web_push_permission.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/entities/web_push_status.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/gateways/staff_web_push_gateway.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/repositories/staff_push_token_repository.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/usecases/register_browser_push_helper.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Runs when the shell opens after sign-in (BRQ-13 A2): reads the browser
/// permission without asking. Granted → registers this browser's token (also
/// after FCM rotated it); not asked and the explanation not yet shown →
/// [WebPushStatus.needsPrompt]; not asked but already explained →
/// [WebPushStatus.dismissed], so the explanation is not shown on every
/// sign-in. The permission is never asked here and never before sign-in.
@lazySingleton
class SetUpStaffWebPushUseCase extends UseCase<WebPushStatus, NoParams> {
  SetUpStaffWebPushUseCase(this._gateway, this._repository, this._session);

  final StaffWebPushGateway _gateway;
  final StaffPushTokenRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<WebPushStatus> call(NoParams params) async {
    final source = '$runtimeType.call';
    if (_session.currentStaff == null) {
      return Left(UnauthorizedFailure(source: source));
    }
    final status = await _resolve();
    unawaited(
      Analytics.track(WebPushUseCaseEvent.status('set_up', status.name)),
    );
    return Right(status);
  }

  Future<WebPushStatus> _resolve() async {
    final permission = (await _gateway.permission()).getOrElse(
      () => WebPushPermission.unsupported,
    );
    switch (permission) {
      case WebPushPermission.unsupported:
        return WebPushStatus.unsupported;
      case WebPushPermission.denied:
        return WebPushStatus.denied;
      case WebPushPermission.granted:
        return registerBrowserPush(_gateway, _repository);
      case WebPushPermission.notAsked:
        // An unreadable flag shows the explanation once more.
        final shown = (await _gateway.wasPromptShown()).getOrElse(() => false);
        return shown ? WebPushStatus.dismissed : WebPushStatus.needsPrompt;
    }
  }
}
