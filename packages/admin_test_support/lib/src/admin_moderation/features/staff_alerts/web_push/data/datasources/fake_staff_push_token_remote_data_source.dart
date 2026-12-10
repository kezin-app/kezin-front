// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/data/datasources/staff_push_token_remote_data_source.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for the staff push token operations until the
/// notifications backend serves them (Q7, D-35). It plays the server: one
/// token per signed-in staff member, a token already held by another member
/// moves to the caller, a blank token is `PUSH_TOKEN_INVALID` and no session
/// is `401` (BRQ-13 A2, R7, R11).
class FakeStaffPushTokenRemoteDataSource
    implements StaffPushTokenRemoteDataSource {
  FakeStaffPushTokenRemoteDataSource(this._session);

  final AdminStaffSessionContract _session;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const registerOp = 'staff_push_token.register';
  static const unregisterOp = 'staff_push_token.unregister';

  static const _path = '/v1/admin/notifications/push-tokens/current';

  /// The token held by each staff member, by staff id.
  final Map<String, String> _tokens = {};

  /// The token held for [staffId], for tests and the demo.
  String? tokenOf(String staffId) => _tokens[staffId];

  @override
  Future<AdminStaffPushTokenResponse> register(String token) async {
    await FakeCallControl.instance.enter(registerOp);
    final staff = _session.currentStaff;
    if (staff == null) {
      throw fakeAdminApiError(
        path: _path,
        method: 'PUT',
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
    final value = token.trim();
    if (value.isEmpty) {
      throw fakeAdminApiError(
        path: _path,
        method: 'PUT',
        statusCode: 422,
        errorCode: 'PUSH_TOKEN_INVALID',
      );
    }
    _tokens.removeWhere((id, held) => held == value && id != staff.userId);
    _tokens[staff.userId] = value;
    return AdminStaffPushTokenResponse(
      language: Language.ru,
      updatedAt: DateTime.now().toUtc(),
    );
  }

  @override
  Future<void> unregister() async {
    await FakeCallControl.instance.enter(unregisterOp);
    final staff = _session.currentStaff;
    if (staff == null) {
      throw fakeAdminApiError(
        path: _path,
        method: 'DELETE',
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
    _tokens.remove(staff.userId);
  }
}
