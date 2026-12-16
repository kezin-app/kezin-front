import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_auth/common/data/fakes/fake_staff_auth_server.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

Matcher _refusedWith(String errorCode) => throwsA(
  isA<DioException>()
      .having((error) => error.response?.statusCode, 'status', 401)
      .having(
        (error) =>
            ((error.response?.data as Map)['details'] as Map)['error_code'],
        'error_code',
        errorCode,
      ),
);

const _staff = AuthStaffIdentity(
  userId: 'staff-admin',
  email: 'admin@example.test',
  displayName: 'Admin',
  role: StaffRole.admin,
  isEmergency: false,
);

void main() {
  late DateTime now;
  late FakeStaffAuthServer server;

  setUp(() {
    now = DateTime.utc(2026, 11, 28, 10);
    server = FakeStaffAuthServer.withClock(() => now);
  });

  test('without a session the refresh has no valid cookie', () {
    expect(server.refresh, _refusedWith('REFRESH_TOKEN_INVALID'));
  });

  test('a refresh rotates the access token of the session', () {
    final signedIn = server.startSession(_staff);

    final refreshed = server.refresh();

    expect(refreshed.accessToken, isNot(signedIn.accessToken));
    expect(refreshed.staff, _staff);
    expect(
      () => server.currentStaff(signedIn.accessToken),
      _refusedWith('INVALID_TOKEN'),
    );
    expect(server.currentStaff(refreshed.accessToken).staff, _staff);
  });

  test('30 minutes without an authenticated call end the session', () {
    final session = server.startSession(_staff);
    now = now.add(const Duration(minutes: 29));
    server.currentStaff(session.accessToken);

    now = now.add(const Duration(minutes: 29));
    expect(server.refresh().staff, _staff);

    now = now.add(const Duration(minutes: 1));
    expect(server.refresh, _refusedWith('SESSION_IDLE_EXPIRED'));
    expect(server.refresh, _refusedWith('REFRESH_TOKEN_INVALID'));
  });

  test('a revoked session answers SESSION_REVOKED once', () {
    final session = server.startSession(_staff);
    server.revoke();

    expect(
      () => server.currentStaff(session.accessToken),
      _refusedWith('SESSION_REVOKED'),
    );
    expect(server.refresh, _refusedWith('REFRESH_TOKEN_INVALID'));
  });

  test('sign-out clears the cookie', () {
    server
      ..startSession(_staff)
      ..signOut();

    expect(server.refresh, _refusedWith('REFRESH_TOKEN_INVALID'));
  });
}
