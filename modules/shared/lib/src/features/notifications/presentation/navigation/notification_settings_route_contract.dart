import 'package:shared/src/common/navigation/client_route_contract.dart';

/// Opens the notification settings (BRQ-10 S2, S3 step 3): the per-type
/// switches and the marketing consent. From the Notifications tab header,
/// Settings -> Notifications and the notification target
/// `notification_settings`. The notifications module owns the screen.
class NotificationSettingsRouteContract extends ClientRouteContract {
  const NotificationSettingsRouteContract();

  @override
  List<Object?> get props => const [];
}
