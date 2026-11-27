import 'package:admin_api/admin_api.dart';

/// `admin_auth_sign_in`: answers with the session or throws what the
/// generated client throws (a `DioException` with an `ErrorResponse` body
/// for an error status).
abstract class SignInRemoteDataSource {
  Future<AuthStaffSessionResponse> signIn(AuthStaffSignInRequest request);
}

/// The data source on the generated `/v1/admin` client. Not registered yet:
/// the staff auth backend does not exist, so `FakeSignInRemoteDataSource`
/// serves [SignInRemoteDataSource]. When the backend exists, register this
/// one (`@Singleton(as: SignInRemoteDataSource)`) and drop the fake.
class SignInRemoteDataSourceImpl implements SignInRemoteDataSource {
  SignInRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AuthStaffSessionResponse> signIn(AuthStaffSignInRequest request) =>
      _api.adminAuth.adminAuthSignIn(body: request);
}
