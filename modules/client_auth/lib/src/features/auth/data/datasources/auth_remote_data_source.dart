import 'package:client_auth/src/features/auth/data/api/kezin_auth_api.dart';
import 'package:injectable/injectable.dart';

/// The `auth` operations of the generated `/v1` client used by sign-in.
abstract interface class AuthRemoteDataSource {
  Future<AuthSmsCodeResponse> requestSmsCode(AuthSmsCodeRequest body);

  Future<AuthSignInResponse> verifySmsCode(AuthSmsCodeVerifyRequest body);
}

@Singleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._api);

  final KezinAuthApi _api;

  @override
  Future<AuthSmsCodeResponse> requestSmsCode(AuthSmsCodeRequest body) =>
      _api.auth.authRequestSmsCode(body: body);

  @override
  Future<AuthSignInResponse> verifySmsCode(AuthSmsCodeVerifyRequest body) =>
      _api.auth.authVerifySmsCode(body: body);
}
