// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_auth/src/features/sign_in/data/datasources/sign_in_remote_data_source.dart';
import 'package:admin_test_support/src/admin_auth/common/data/fakes/fake_staff_auth_server.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// A seeded test double for `admin_auth_sign_in` until the staff auth backend
/// exists. It answers like the contract: an [AuthStaffSessionResponse], or a
/// `DioException` bad response with an `ErrorResponse` JSON body, so the
/// repository's error mapping runs as it will against the server.
///
/// Accounts (password `admin-demo`): `super.admin@example.test`,
/// `admin@example.test`, `moderator@example.test`, `support@example.test`,
/// `emergency@example.test` (emergency super admin); `locked@example.test`,
/// `disabled@example.test` and `suspended@example.test` are refused. Any other
/// e-mail or a wrong password is `STAFF_CREDENTIALS_INVALID`; the fifth
/// failure in a row for one e-mail locks it for 15 minutes (A16); more than
/// 20 attempts in a minute are `RATE_LIMITED`. A successful sign-in opens
/// a session in [FakeStaffAuthServer], as the server sets the refresh
/// cookie.
class FakeSignInRemoteDataSource implements SignInRemoteDataSource {
  FakeSignInRemoteDataSource(FakeStaffAuthServer server)
    : this.withClock(
        DateTime.now,
        server: server,
        delay: const Duration(milliseconds: 300),
      );

  @visibleForTesting
  FakeSignInRemoteDataSource.withClock(
    this._now, {
    required this._server,
    this.delay = Duration.zero,
  });

  final DateTime Function() _now;
  final FakeStaffAuthServer _server;
  final Duration delay;

  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const signInOp = 'sign_in.sign_in';

  static const password = 'admin-demo';
  static const _lockDuration = Duration(minutes: 15);
  static const _maxFailures = 5;
  static const _rateWindow = Duration(minutes: 1);
  static const _maxAttemptsPerWindow = 20;
  static const _path = '/v1/admin/auth/sign-in';

  static const _accounts = <String, _SeededStaff>{
    'super.admin@example.test': _SeededStaff(
      'Super Admin',
      StaffRole.superAdmin,
    ),
    'admin@example.test': _SeededStaff('Admin', StaffRole.admin),
    'moderator@example.test': _SeededStaff('Moderator', StaffRole.moderator),
    'support@example.test': _SeededStaff('Support', StaffRole.support),
    'emergency@example.test': _SeededStaff(
      'Emergency Admin',
      StaffRole.superAdmin,
      isEmergency: true,
    ),
  };

  final List<DateTime> _attempts = [];
  final Map<String, int> _failures = {};
  final Map<String, DateTime> _lockedUntil = {};

  @override
  Future<AuthStaffSessionResponse> signIn(
    AuthStaffSignInRequest request,
  ) async {
    await FakeCallControl.instance.enter(signInOp);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final now = _now().toUtc();
    final email = request.email.trim().toLowerCase();

    _attempts
      ..removeWhere((at) => now.difference(at) >= _rateWindow)
      ..add(now);
    if (_attempts.length > _maxAttemptsPerWindow) {
      throw _error(
        429,
        'RATE_LIMITED',
        retryAt: _attempts.first.add(_rateWindow),
      );
    }

    switch (email) {
      case 'locked@example.test':
        throw _error(403, 'STAFF_ACCOUNT_LOCKED', blockedUntil: _lockEnd(now));
      case 'disabled@example.test':
        throw _error(403, 'STAFF_ACCOUNT_DISABLED');
      case 'suspended@example.test':
        throw _error(403, 'ACCOUNT_SUSPENDED');
    }

    final lockedUntil = _lockedUntil[email];
    if (lockedUntil != null) {
      if (lockedUntil.isAfter(now)) {
        throw _error(403, 'STAFF_ACCOUNT_LOCKED', blockedUntil: lockedUntil);
      }
      _lockedUntil.remove(email);
      _failures.remove(email);
    }

    final account = _accounts[email];
    if (account == null || request.password != password) {
      final failures = (_failures[email] ?? 0) + 1;
      if (failures >= _maxFailures) {
        _failures.remove(email);
        final until = _lockedUntil[email] = _lockEnd(now);
        throw _error(403, 'STAFF_ACCOUNT_LOCKED', blockedUntil: until);
      }
      _failures[email] = failures;
      throw _error(401, 'STAFF_CREDENTIALS_INVALID');
    }

    _failures.remove(email);
    return _server.startSession(
      AuthStaffIdentity(
        userId:
            'fake-staff-${account.role.value}'
            '${account.isEmergency ? '-emergency' : ''}',
        email: email,
        displayName: account.displayName,
        role: account.role,
        isEmergency: account.isEmergency,
      ),
    );
  }

  static DateTime _lockEnd(DateTime now) => now.add(_lockDuration);

  static DioException _error(
    int statusCode,
    String errorCode, {
    DateTime? blockedUntil,
    DateTime? retryAt,
  }) {
    final request = RequestOptions(path: _path, method: 'POST');
    final body = ErrorResponse(
      message: errorCode,
      code: statusCode,
      details: ErrorDetails(
        type: ErrorPresentation.banner,
        statusCode: statusCode,
        errorCode: errorCode,
        blockedUntil: blockedUntil,
        retryAt: retryAt,
      ),
    );
    return DioException.badResponse(
      statusCode: statusCode,
      requestOptions: request,
      response: Response<Object?>(
        requestOptions: request,
        statusCode: statusCode,
        data: body.toJson(),
      ),
    );
  }
}

class _SeededStaff {
  const _SeededStaff(this.displayName, this.role, {this.isEmergency = false});

  final String displayName;
  final StaffRole role;
  final bool isEmergency;
}
