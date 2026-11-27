import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_auth/src/features/password_setup/data/datasources/password_setup_remote_data_source.dart';
import 'package:admin_auth/src/features/password_setup/data/repositories/password_setup_repository_impl.dart';
import 'package:admin_auth/src/features/password_setup/domain/failures/password_setup_failure.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockPasswordSetupRemoteDataSource extends Mock
    implements PasswordSetupRemoteDataSource {}

DioException _errorResponse(int statusCode, String errorCode) {
  final request = RequestOptions(path: '/v1/admin/auth/password-setup');
  return DioException.badResponse(
    statusCode: statusCode,
    requestOptions: request,
    response: Response<Object?>(
      requestOptions: request,
      statusCode: statusCode,
      data: {
        'message': 'Server text',
        'code': statusCode,
        'details': {
          'type': 'banner',
          'status_code': statusCode,
          'error_code': errorCode,
        },
      },
    ),
  );
}

void main() {
  late _MockPasswordSetupRemoteDataSource dataSource;
  late PasswordSetupRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      const api.AuthStaffPasswordSetupRequest(setupToken: '', password: ''),
    );
  });

  setUp(() {
    dataSource = _MockPasswordSetupRemoteDataSource();
    repository = PasswordSetupRepositoryImpl(dataSource);
  });

  Future<Failure> failureFor(Object error) async {
    when(() => dataSource.setUpPassword(any())).thenThrow(error);
    final result = await repository.setUpPassword(
      token: 'token',
      password: 'secret',
    );
    return result.fold((failure) => failure, (_) => fail('expected failure'));
  }

  test('success sends the token and the password', () async {
    when(
      () => dataSource.setUpPassword(any()),
    ).thenAnswer((_) async => const api.SuccessResponse(message: 'ok'));

    final result = await repository.setUpPassword(
      token: 'token-1',
      password: 'secret',
    );

    expect(result, const Right<Failure, Unit>(unit));
    final request =
        verify(() => dataSource.setUpPassword(captureAny())).captured.single
            as api.AuthStaffPasswordSetupRequest;
    expect(request.toJson(), {'setup_token': 'token-1', 'password': 'secret'});
  });

  test('SETUP_TOKEN_INVALID is an invalid link', () async {
    expect(
      await failureFor(_errorResponse(410, 'SETUP_TOKEN_INVALID')),
      isA<SetupTokenInvalidFailure>(),
    );
  });

  test('PASSWORD_TOO_WEAK is a weak password', () async {
    expect(
      await failureFor(_errorResponse(422, 'PASSWORD_TOO_WEAK')),
      isA<PasswordTooWeakFailure>(),
    );
  });

  test('another code stays an admin API failure', () async {
    final failure = await failureFor(_errorResponse(422, 'VALIDATION_FAILED'));

    expect(failure, isA<api.AdminApiFailure>());
    expect((failure as api.AdminApiFailure).errorCode, 'VALIDATION_FAILED');
  });

  test('a transport error is the shared failure', () async {
    final failure = await failureFor(
      DioException.connectionError(
        requestOptions: RequestOptions(path: '/v1/admin/auth/password-setup'),
        reason: 'offline',
      ),
    );

    expect(failure, isA<NoConnectionFailure>());
  });
}
