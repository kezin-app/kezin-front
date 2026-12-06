import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// `admin_notifications_list_staff_alerts` and
/// `admin_notifications_mark_staff_alert_read`: answers with the generated
/// client's types or throws what it throws (a `DioException`).
abstract class StaffAlertRemoteDataSource {
  Future<AdminStaffAlertPageResponse> list({
    required int pageNumber,
    required int limit,
    required bool unreadOnly,
  });

  Future<AdminStaffAlert> markRead(String alertId);
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(
  as: StaffAlertRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
class StaffAlertRemoteDataSourceImpl implements StaffAlertRemoteDataSource {
  StaffAlertRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminStaffAlertPageResponse> list({
    required int pageNumber,
    required int limit,
    required bool unreadOnly,
  }) => _api.adminNotifications.adminNotificationsListStaffAlerts(
    pageNumber: pageNumber,
    limit: limit,
    unreadOnly: unreadOnly ? true : null,
  );

  @override
  Future<AdminStaffAlert> markRead(String alertId) => _api.adminNotifications
      .adminNotificationsMarkStaffAlertRead(alertId: alertId);
}
