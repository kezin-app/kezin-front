import 'package:admin_api/admin_api.dart';

/// `admin_auth_set_up_password`: answers with the confirmation or throws what
/// the generated client throws (a `DioException` with an `ErrorResponse`
/// body for an error status).
abstract class PasswordSetupRemoteDataSource {
  Future<SuccessResponse> setUpPassword(AuthStaffPasswordSetupRequest request);
}

/// The data source on the generated `/v1/admin` client. Not registered yet:
/// the staff auth backend does not exist, so
/// `FakePasswordSetupRemoteDataSource` serves [PasswordSetupRemoteDataSource].
/// When the backend exists, register this one
/// (`@Singleton(as: PasswordSetupRemoteDataSource)`) and drop the fake.
class PasswordSetupRemoteDataSourceImpl
    implements PasswordSetupRemoteDataSource {
  PasswordSetupRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<SuccessResponse> setUpPassword(
    AuthStaffPasswordSetupRequest request,
  ) => _api.adminAuth.adminAuthSetUpPassword(body: request);
}
