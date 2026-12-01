import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/entities/web_push_status.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/gateways/staff_web_push_gateway.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// "Not now" on the explanation: the browser is not asked and the
/// explanation is not shown again on later sign-ins (BRQ-13 A2). The alerts
/// screen still offers to turn notifications on.
@lazySingleton
class DismissStaffWebPushPromptUseCase
    extends UseCase<WebPushStatus, NoParams> {
  DismissStaffWebPushPromptUseCase(this._gateway);

  final StaffWebPushGateway _gateway;

  @override
  FutureEither<WebPushStatus> call(NoParams params) async {
    try {
      await _gateway.markPromptShown();
    } on Object {
      // The explanation may come back; the staff member is not blocked.
    }
    return const Right(WebPushStatus.dismissed);
  }
}
