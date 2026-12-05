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

/// "Allow notifications": opens the browser permission prompt (only after a
/// click, only when signed in), then registers this browser's token when the
/// permission is granted (BRQ-13 A2). The explanation counts as shown, so it
/// does not come back on every sign-in. A browser that blocks notifications
/// gives [WebPushStatus.denied]; one that closes the prompt without an
/// answer gives [WebPushStatus.dismissed].
@lazySingleton
class EnableStaffWebPushUseCase extends UseCase<WebPushStatus, NoParams> {
  EnableStaffWebPushUseCase(this._gateway, this._repository, this._session);

  final StaffWebPushGateway _gateway;
  final StaffPushTokenRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<WebPushStatus> call(NoParams params) async {
    final source = '$runtimeType.call';
    if (_session.currentStaff == null) {
      return Left(UnauthorizedFailure(source: source));
    }
    final status = await _enable();
    unawaited(
      Analytics.track(WebPushUseCaseEvent.status('enable', status.name)),
    );
    return Right(status);
  }

  /// A browser error is [WebPushStatus.failed].
  Future<WebPushStatus> _enable() async {
    final marked = await _gateway.markPromptShown();
    if (marked.isLeft()) return WebPushStatus.failed;
    final requested = await _gateway.requestPermission();
    final permission = requested.fold<WebPushPermission?>(
      (_) => null,
      (permission) => permission,
    );
    return switch (permission) {
      null => WebPushStatus.failed,
      WebPushPermission.unsupported => WebPushStatus.unsupported,
      WebPushPermission.denied => WebPushStatus.denied,
      WebPushPermission.notAsked => WebPushStatus.dismissed,
      WebPushPermission.granted => await registerBrowserPush(
        _gateway,
        _repository,
      ),
    };
  }
}
