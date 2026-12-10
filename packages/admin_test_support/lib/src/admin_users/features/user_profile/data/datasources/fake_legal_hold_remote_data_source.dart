// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_user_seed.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_users_store.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:admin_users/src/features/user_profile/data/datasources/legal_hold_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:shared/admin_navigation.dart';

/// A test double for the legal-hold operations (tests only)
/// (BRQ-13 A11, R6). Super admin, Admin and moderators
/// place and release; others are `FORBIDDEN`. A reason of 5 to 500 characters
/// (1000 on release) is required (`VALIDATION_ERROR`), an unknown user is
/// `USER_NOT_FOUND`, an unknown hold `ADMIN_LEGAL_HOLD_NOT_FOUND`, a released
/// one `ADMIN_LEGAL_HOLD_ALREADY_RELEASED`. The state lives in
/// [FakeUsersStore].
class FakeLegalHoldRemoteDataSource implements LegalHoldRemoteDataSource {
  FakeLegalHoldRemoteDataSource(this._session, this._store);

  final AdminStaffSessionContract _session;
  final FakeUsersStore _store;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const placeOp = 'users.legal_hold_place';
  static const releaseOp = 'users.legal_hold_release';

  @override
  Future<AdminLegalHoldResponse> place({
    required String userId,
    required String reason,
  }) async {
    await FakeCallControl.instance.enter(placeOp);
    final by = _staff(userId);
    _requireUser(userId);
    if (reason.trim().length < 5 || reason.trim().length > 500) {
      throw _error(userId, 422, 'VALIDATION_ERROR');
    }
    return _store.placeHold(userId, reason.trim(), by);
  }

  @override
  Future<AdminLegalHoldResponse> release({
    required String userId,
    required String holdId,
    required String reason,
  }) async {
    await FakeCallControl.instance.enter(releaseOp);
    final by = _staff(userId);
    _requireUser(userId);
    if (reason.trim().length < 5 || reason.trim().length > 1000) {
      throw _error(userId, 422, 'VALIDATION_ERROR');
    }
    final hold = _store.holdsOf(userId).where((h) => h.holdId == holdId);
    if (hold.isEmpty) throw _error(userId, 404, 'ADMIN_LEGAL_HOLD_NOT_FOUND');
    if (hold.first.releasedAt != null) {
      throw _error(userId, 409, 'ADMIN_LEGAL_HOLD_ALREADY_RELEASED');
    }
    return _store.releaseHold(userId, holdId, by) ?? hold.first;
  }

  AdminStaffRef _staff(String userId) {
    final staff = _session.currentStaff;
    if (staff == null) throw _error(userId, 401, 'UNAUTHORIZED');
    if (staff.role == AdminStaffRole.support) {
      throw _error(userId, 403, 'FORBIDDEN');
    }
    return AdminStaffRef(
      userId: staff.userId,
      displayName: staff.displayName,
      role: switch (staff.role) {
        AdminStaffRole.superAdmin => AdminUserRole.superAdmin,
        AdminStaffRole.admin => AdminUserRole.admin,
        _ => AdminUserRole.moderator,
      },
    );
  }

  void _requireUser(String userId) {
    for (var i = 1; i <= 26; i++) {
      if (FakeUserSeed.idOf(i) == userId) return;
    }
    throw _error(userId, 404, 'USER_NOT_FOUND');
  }

  DioException _error(String userId, int status, String code) =>
      fakeAdminApiError(
        path: '/v1/admin/users/$userId/legal-holds',
        method: 'POST',
        statusCode: status,
        errorCode: code,
      );
}
