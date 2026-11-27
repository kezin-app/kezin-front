import 'package:client_auth/src/features/auth/data/api/kezin_auth_api.dart';
import 'package:client_auth/src/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:client_auth/src/features/auth/data/mappers/auth_failure_mapper.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart';
import 'package:client_auth/src/features/auth/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/features/auth/domain/entities/sms_sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@Singleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._remoteDataSource,
    this._tokenStorage,
    this._deviceInfoService,
  );

  /// Contract `AuthDeviceInfo.device_label` limit.
  static const _deviceLabelMaxLength = 128;

  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;
  final DeviceInfoService _deviceInfoService;

  @override
  FutureEither<SmsCodeRequest> requestSmsCode(PhoneNumber phone) async {
    try {
      final response = await _remoteDataSource.requestSmsCode(
        AuthSmsCodeRequest(phone: phone.e164),
      );
      return Right(
        SmsCodeRequest(
          otpRequestId: response.otpRequestId,
          codeLength: response.codeLength.value,
          expiresAt: response.expiresAt,
          resendAvailableAt: response.resendAvailableAt,
        ),
      );
    } on Object catch (error) {
      return Left(await _failure(error, '$runtimeType.requestSmsCode'));
    }
  }

  @override
  FutureEither<SmsSignInOutcome> verifySmsCode(
    VerifySmsCodeParams params,
  ) async {
    try {
      final response = await _remoteDataSource.verifySmsCode(
        AuthSmsCodeVerifyRequest(
          otpRequestId: params.otpRequestId,
          code: params.code,
          device: await _device(),
        ),
      );
      switch (response) {
        case AuthSignedIn(:final userId, :final tokens, :final consentRequired):
          await _tokenStorage.saveAccessToken(tokens.accessToken);
          await _tokenStorage.saveRefreshToken(tokens.refreshToken);
          return Right(
            SmsSignedIn(userId: userId, consentRequired: consentRequired),
          );
        case AuthRegistrationRequired(
          :final registrationToken,
          :final registrationExpiresAt,
        ):
          return Right(
            SmsRegistrationRequired(
              token: RegistrationToken(
                value: registrationToken,
                expiresAt: registrationExpiresAt,
              ),
            ),
          );
      }
    } on Object catch (error) {
      return Left(await _failure(error, '$runtimeType.verifySmsCode'));
    }
  }

  /// The session-list label only: platform and model, no identifier.
  Future<AuthDeviceInfo> _device() async {
    final info = await _deviceInfoService.getDeviceInfo();
    final model = info.model.trim();
    return AuthDeviceInfo(
      platform: switch (ClientHeadersProvider.clientPlatform) {
        'ios' => ClientPlatform.ios,
        'android' => ClientPlatform.android,
        // Web and the desktop development builds.
        _ => ClientPlatform.web,
      },
      deviceLabel: model.isEmpty
          ? null
          : model.length > _deviceLabelMaxLength
          ? model.substring(0, _deviceLabelMaxLength)
          : model,
    );
  }

  Future<Failure> _failure(Object error, String source) async {
    if (error is Exception) {
      return (await error.toFailure(source: source)).toAuthFailure();
    }
    // A response that does not match the contract (generated decoders
    // throw errors, not exceptions).
    return InvalidResponseFailure(source: source);
  }
}
