import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// `admin_notifications_list_staff_alerts` and
/// `admin_notifications_mark_staff_alert_read`: answers with the generated
/// client's types or throws what it throws (a `DioException`). `background`
/// marks a request the app sends on its own: the server does not count it as
/// activity for the 30-minute idle sign-out (BRQ-13 A16, R11).
abstract class StaffAlertRemoteDataSource {
  Future<AdminStaffAlertPageResponse> list({
    required int pageNumber,
    required int limit,
    required bool unreadOnly,
    bool background = false,
  });

  Future<AdminStaffAlert> markRead(String alertId);
}

/// The data source on the generated `/v1/admin` client.
@LazySingleton(as: StaffAlertRemoteDataSource)
class StaffAlertRemoteDataSourceImpl implements StaffAlertRemoteDataSource {
  StaffAlertRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminStaffAlertPageResponse> list({
    required int pageNumber,
    required int limit,
    required bool unreadOnly,
    bool background = false,
  }) => _api.adminNotifications.adminNotificationsListStaffAlerts(
    pageNumber: pageNumber,
    limit: limit,
    unreadOnly: unreadOnly ? true : null,
    xBackgroundRequest: background ? true : null,
  );

  @override
  Future<AdminStaffAlert> markRead(String alertId) => _api.adminNotifications
      .adminNotificationsMarkStaffAlertRead(alertId: alertId);
}
