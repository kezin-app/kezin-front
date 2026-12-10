import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_auth/features/password_setup/data/datasources/fake_password_setup_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakePasswordSetupRemoteDataSource fake;

  setUp(
    () => fake = FakePasswordSetupRemoteDataSource.withDelay(Duration.zero),
  );

  Future<SuccessResponse> submit(String token, String password) =>
      fake.setUpPassword(
        AuthStaffPasswordSetupRequest(setupToken: token, password: password),
      );

  Matcher refusedWith(int status, String errorCode) => throwsA(
    isA<DioException>()
        .having((e) => e.response?.statusCode, 'status', status)
        .having(
          (e) => switch (e.response?.data) {
            final Map<String, Object?> body => ErrorResponse.fromJson(
              body,
            ).details.errorCode,
            _ => null,
          },
          'error_code',
          errorCode,
        ),
  );

  final token = FakePasswordSetupRemoteDataSource.demoTokens.first;

  test('a demo token works once, then it is invalid', () async {
    expect((await submit(token, 'correct horse battery')).message, isNotEmpty);

    await expectLater(
      submit(token, 'correct horse battery'),
      refusedWith(410, 'SETUP_TOKEN_INVALID'),
    );
  });

  test('the expired token and unknown tokens are invalid', () async {
    await expectLater(
      submit(FakePasswordSetupRemoteDataSource.expiredToken, 'x1y2z3w4v5u6'),
      refusedWith(410, 'SETUP_TOKEN_INVALID'),
    );
    await expectLater(
      submit('unknown-token-000000000000000000000', 'x1y2z3w4v5u6'),
      refusedWith(410, 'SETUP_TOKEN_INVALID'),
    );
  });

  test('a common or repetitive password is too weak', () async {
    await expectLater(
      submit(token, 'Password1234'),
      refusedWith(422, 'PASSWORD_TOO_WEAK'),
    );
    await expectLater(
      submit(token, 'abababababab'),
      refusedWith(422, 'PASSWORD_TOO_WEAK'),
    );
    // A refused password does not use the token up.
    expect((await submit(token, 'correct horse battery')).message, isNotEmpty);
  });

  test('more than 72 bytes is a validation failure', () async {
    await expectLater(
      submit(token, 'ж' * 37),
      refusedWith(422, 'VALIDATION_FAILED'),
    );
  });
}
