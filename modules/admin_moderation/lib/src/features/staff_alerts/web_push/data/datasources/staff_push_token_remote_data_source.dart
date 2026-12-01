import 'package:admin_api/admin_api.dart';

/// `admin_notifications_register_staff_push_token` and
/// `admin_notifications_delete_staff_push_token`: answers with the generated
/// client's types or throws what it throws (a `DioException`).
abstract class StaffPushTokenRemoteDataSource {
  Future<AdminStaffPushTokenResponse> register(String token);

  Future<void> unregister();
}

/// The data source on the generated `/v1/admin` client. Not registered yet:
/// the notifications backend does not store staff push tokens (Q7), so
/// `FakeStaffPushTokenRemoteDataSource` serves
/// [StaffPushTokenRemoteDataSource]. When the backend exists, register this
/// one (`@Singleton(as: StaffPushTokenRemoteDataSource)`) and drop the fake.
class StaffPushTokenRemoteDataSourceImpl
    implements StaffPushTokenRemoteDataSource {
  StaffPushTokenRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminStaffPushTokenResponse> register(String token) =>
      _api.adminNotifications.adminNotificationsRegisterStaffPushToken(
        body: AdminStaffPushTokenRequest(token: token),
      );

  @override
  Future<void> unregister() async {
    await _api.adminNotifications.adminNotificationsDeleteStaffPushToken();
  }
}
