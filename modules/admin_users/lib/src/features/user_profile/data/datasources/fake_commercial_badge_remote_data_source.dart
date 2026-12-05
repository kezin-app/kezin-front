import 'package:admin_api/admin_api.dart';
import 'package:admin_users/src/common/data/fakes/fake_admin_api_error.dart';
import 'package:admin_users/src/common/data/fakes/fake_user_seed.dart';
import 'package:admin_users/src/common/data/fakes/fake_users_store.dart';
import 'package:admin_users/src/features/user_profile/data/datasources/commercial_badge_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// A stand-in for `admin_users_set_commercial_badge`
/// (`AdminBackend.fakeEnvironment`, offline work and tests) (BRQ-02 S7, A11).
/// Super admin, Admin and moderators set or clear the badge (set by a
/// moderator); Support is `FORBIDDEN`, an unknown user is `USER_NOT_FOUND`, a
/// reason of under 5 characters `VALIDATION_ERROR`. The state lives in
/// [FakeUsersStore], so the profile shows it.
@LazySingleton(
  as: CommercialBadgeRemoteDataSource,
  env: [AdminBackend.fakeEnvironment],
)
class FakeCommercialBadgeRemoteDataSource
    implements CommercialBadgeRemoteDataSource {
  FakeCommercialBadgeRemoteDataSource(this._session, this._store);

  final AdminStaffSessionContract _session;
  final FakeUsersStore _store;

  @override
  Future<AdminUserCommercialBadgeResponse> set({
    required String userId,
    required bool isCommercial,
    required String reason,
  }) async {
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
