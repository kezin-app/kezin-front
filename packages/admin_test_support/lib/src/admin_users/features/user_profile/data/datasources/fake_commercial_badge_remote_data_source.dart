// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_user_seed.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_users_store.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:admin_users/src/features/user_profile/data/datasources/commercial_badge_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:shared/admin_navigation.dart';

/// A test double for `admin_users_set_commercial_badge`
/// (tests only) (BRQ-02 S7, A11).
/// Super admin, Admin and moderators set or clear the badge (set by a
/// moderator); Support is `FORBIDDEN`, an unknown user is `USER_NOT_FOUND`, a
/// reason of under 5 characters `VALIDATION_ERROR`. The state lives in
/// [FakeUsersStore], so the profile shows it.
class FakeCommercialBadgeRemoteDataSource
    implements CommercialBadgeRemoteDataSource {
  FakeCommercialBadgeRemoteDataSource(this._session, this._store);

  final AdminStaffSessionContract _session;
  final FakeUsersStore _store;

  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const setOp = 'users.commercial_badge';

  @override
  Future<AdminUserCommercialBadgeResponse> set({
    required String userId,
    required bool isCommercial,
    required String reason,
  }) async {
    await FakeCallControl.instance.enter(setOp);
    final staff = _session.currentStaff;
    if (staff == null) throw _error(userId, 401, 'UNAUTHORIZED');
    if (staff.role == AdminStaffRole.support) {
      throw _error(userId, 403, 'FORBIDDEN');
    }
    final known = [
      for (var i = 1; i <= 26; i++) FakeUserSeed.idOf(i),
    ].contains(userId);
    if (!known) throw _error(userId, 404, 'USER_NOT_FOUND');
    if (reason.trim().length < 5 || reason.trim().length > 1000) {
      throw _error(userId, 422, 'VALIDATION_ERROR');
    }
    return _store.setBadge(userId, isCommercial: isCommercial);
  }

  DioException _error(String userId, int status, String code) =>
      fakeAdminApiError(
        path: '/v1/admin/users/$userId/commercial-badge',
        method: 'PUT',
        statusCode: status,
        errorCode: code,
      );
}
