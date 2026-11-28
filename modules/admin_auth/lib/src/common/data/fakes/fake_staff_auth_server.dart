import 'package:admin_api/admin_api.dart';
import 'package:admin_auth/src/common/data/fakes/fake_admin_api_error.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// The session state of the staff auth backend, faked in memory until that
/// backend exists. The fake sign-in opens a session here (as the server
/// sets the `kezin_staff_refresh` cookie); the fake session data source
/// refreshes, reads and ends it.
///
/// The fakes sit behind the data sources, so their calls never pass the
/// admin Dio and its `401` renewal: this server checks idle expiry (30
/// minutes since the last authenticated call, BRQ-13 A16) and revocation,
/// but not the 5-minute access token lifetime. Being in memory, it is gone
/// after a reload, so a reload signs out with the fake; against the real
/// backend the cookie restores the session.
@lazySingleton
class FakeStaffAuthServer {
  FakeStaffAuthServer() : this.withClock(DateTime.now);

  @visibleForTesting
  FakeStaffAuthServer.withClock(this._now);

  static const idleTimeout = Duration(minutes: 30);
  static const accessLifetime = Duration(minutes: 5);

  static const _refreshPath = '/v1/admin/auth/refresh';
  static const _mePath = '/v1/admin/auth/me';

  final DateTime Function() _now;
  _FakeSession? _session;
  int _issued = 0;

  /// Opens a new session for [staff] (sign-in) and answers with its tokens.
  AuthStaffSessionResponse startSession(AuthStaffIdentity staff) {
    final session = _session = _FakeSession(staff, _now().toUtc());
    return _issue(session);
  }

  /// `admin_auth_refresh_token`: rotates the access token of the session
  /// the "cookie" points to.
  AuthStaffSessionResponse refresh() {
    final session = _liveSession(_refreshPath, 'POST');
    if (session == null) {
      throw _error(_refreshPath, 'POST', 'REFRESH_TOKEN_INVALID');
    }
    return _issue(session);
  }

  /// `admin_auth_get_current_staff` for a request carrying [accessToken].
  AuthStaffMeResponse currentStaff(String? accessToken) {
    final session = _liveSession(_mePath, 'GET');
    if (session == null ||
        accessToken == null ||
        accessToken != session.accessToken) {
      throw _error(_mePath, 'GET', 'INVALID_TOKEN');
    }
    session.lastActivity = _now().toUtc();
    return AuthStaffMeResponse(
      staff: session.staff,
      idleExpiresAt: session.lastActivity.add(idleTimeout),
    );
  }

  /// `admin_auth_sign_out`: ends the session and clears the "cookie".
  void signOut() => _session = null;

  /// Ends the session as "signed out everywhere" would (SESSION_REVOKED).
  @visibleForTesting
  void revoke() => _session?.revoked = true;

  _FakeSession? _liveSession(String path, String method) {
    final session = _session;
    if (session == null) return null;
    if (session.revoked) {
      _session = null;
      throw _error(path, method, 'SESSION_REVOKED');
    }
    if (!_now().toUtc().isBefore(session.lastActivity.add(idleTimeout))) {
      _session = null;
      throw _error(path, method, 'SESSION_IDLE_EXPIRED');
    }
    return session;
  }

  AuthStaffSessionResponse _issue(_FakeSession session) {
    final now = _now().toUtc();
    final token = session.accessToken = 'fake-staff-access-${++_issued}';
    return AuthStaffSessionResponse(
      accessToken: token,
      tokenType: AuthStaffSessionResponseTokenType.bearer,
      accessExpiresAt: now.add(accessLifetime),
      idleExpiresAt: session.lastActivity.add(idleTimeout),
      staff: session.staff,
    );
  }

  static Exception _error(String path, String method, String errorCode) =>
      fakeAdminApiError(
        path: path,
        method: method,
        statusCode: 401,
        errorCode: errorCode,
      );
}

class _FakeSession {
  _FakeSession(this.staff, this.lastActivity);

  final AuthStaffIdentity staff;
  DateTime lastActivity;
  String accessToken = '';
  bool revoked = false;
}
