import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// `admin_users_get_user`. Throws what the generated client throws (a
/// `DioException`). The profile's tabs are read through
/// `UserTabRemoteDataSource`.
abstract class UserProfileRemoteDataSource {
  Future<AdminUserProfileResponse> getUser({
    required String userId,
    required AdminUserAccessReason accessReason,
    String? caseId,
  });
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(
  as: UserProfileRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
class UserProfileRemoteDataSourceImpl implements UserProfileRemoteDataSource {
  UserProfileRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminUserProfileResponse> getUser({
    required String userId,
    required AdminUserAccessReason accessReason,
    String? caseId,
  }) => _api.adminUsers.adminUsersGetUser(
    userId: userId,
    accessReason: accessReason,
    caseId: caseId,
  );
}
