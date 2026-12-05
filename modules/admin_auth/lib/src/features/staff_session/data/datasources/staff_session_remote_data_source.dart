import 'package:admin_api/admin_api.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// The staff session operations: answers like the generated client, or
/// throws what it throws (a `DioException` with an `ErrorResponse` body for
/// an error status).
abstract class StaffSessionRemoteDataSource {
  /// `admin_auth_refresh_token`; the browser sends the refresh cookie.
  Future<AuthStaffSessionResponse> refresh();

  /// `admin_auth_get_current_staff`.
  Future<AuthStaffMeResponse> currentStaff();

  /// `admin_auth_sign_out`; the server clears the refresh cookie.
  Future<void> signOut();
}

/// The data source on the `/v1/admin` clients. Not registered yet: the
/// Registered for `AdminBackend.realEnvironment`; the seeded fake serves the
/// same interface for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(
  as: StaffSessionRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
class StaffSessionRemoteDataSourceImpl implements StaffSessionRemoteDataSource {
  StaffSessionRemoteDataSourceImpl(this._api, this._refreshClient);

  final AdminApi _api;
  final AdminAuthRefreshClient _refreshClient;

  /// The generated `adminAuthRefreshToken` needs the cookie value, which the
  /// app cannot read; [AdminAuthRefreshClient] lets the browser send it.
  @override
  Future<AuthStaffSessionResponse> refresh() => _refreshClient.refreshToken();

  @override
  Future<AuthStaffMeResponse> currentStaff() =>
      _api.adminAuth.adminAuthGetCurrentStaff();

  /// A `401` here must not renew the session it is ending.
  @override
  Future<void> signOut() => _api.adminAuth.adminAuthSignOut(
    options: Options(
      extra: const {StaffSessionInterceptor.skipRenewalKey: true},
    ),
  );
}
