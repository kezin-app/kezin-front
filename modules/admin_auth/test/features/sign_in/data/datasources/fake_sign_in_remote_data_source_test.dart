import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_auth/common/data/fakes/fake_staff_auth_server.dart';
import 'package:admin_test_support/src/admin_auth/features/sign_in/data/datasources/fake_sign_in_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DateTime now;
  late FakeSignInRemoteDataSource fake;

  setUp(() {
    now = DateTime.utc(2026, 11, 27, 10);
    fake = FakeSignInRemoteDataSource.withClock(
      () => now,
      server: FakeStaffAuthServer.withClock(() => now),
    );
  });

  Future<AuthStaffSessionResponse> signIn(String email, [String? password]) =>
      fake.signIn(
        AuthStaffSignInRequest(
          email: email,
          password: password ?? FakeSignInRemoteDataSource.password,
        ),
      );

  Future<ErrorDetails> errorOf(String email, [String? password]) async {
    try {
      await signIn(email, password);
    } on DioException catch (e) {
      expect(e.type, DioExceptionType.badResponse);
      return ErrorResponse.fromJson(
        e.response?.data as Map<String, Object?>,
      ).details;
    }
    fail('expected an error response');
  }

  test('a seeded account signs in', () async {
    final session = await signIn('emergency@example.test');

    expect(session.accessToken, isNotEmpty);
    expect(session.staff.role, StaffRole.superAdmin);
    expect(session.staff.isEmergency, isTrue);
  });

  test('a wrong password and an unknown e-mail give the same code', () async {
    expect(
      (await errorOf('admin@example.test', 'wrong')).errorCode,
      'STAFF_CREDENTIALS_INVALID',
    );
    expect(
      (await errorOf('nobody@example.test')).errorCode,
      'STAFF_CREDENTIALS_INVALID',
    );
  });

  test('the fifth failure in a row locks the e-mail for 15 minutes', () async {
    for (var i = 0; i < 4; i++) {
      expect(
        (await errorOf('admin@example.test', 'wrong')).errorCode,
        'STAFF_CREDENTIALS_INVALID',
      );
    }
    final locked = await errorOf('admin@example.test', 'wrong');
    expect(locked.errorCode, 'STAFF_ACCOUNT_LOCKED');
    expect(locked.blockedUntil, now.add(const Duration(minutes: 15)));

    // Locked even with the right password, until the lock ends.
    expect(
      (await errorOf('admin@example.test')).errorCode,
      'STAFF_ACCOUNT_LOCKED',
    );
    now = now.add(const Duration(minutes: 15));
    expect(
      (await signIn('admin@example.test')).staff.email,
      'admin@example.test',
    );
  });

  test('seeded refusals answer with their codes', () async {
    expect(
      (await errorOf('locked@example.test')).errorCode,
      'STAFF_ACCOUNT_LOCKED',
    );
    expect(
      (await errorOf('disabled@example.test')).errorCode,
      'STAFF_ACCOUNT_DISABLED',
    );
    expect(
      (await errorOf('suspended@example.test')).errorCode,
      'ACCOUNT_SUSPENDED',
    );
  });

  test('more than 20 attempts in a minute are rate limited', () async {
    for (var i = 0; i < 20; i++) {
      await signIn('support@example.test');
    }
    expect((await errorOf('support@example.test')).errorCode, 'RATE_LIMITED');
  });
}
