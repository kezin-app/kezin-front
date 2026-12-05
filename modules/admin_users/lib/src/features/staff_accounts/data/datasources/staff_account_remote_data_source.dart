import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// The staff-account operations of the users module. Throws what the
/// generated client throws (a `DioException`).
abstract class StaffAccountRemoteDataSource {
  Future<AdminStaffAccountPageResponse> list({
    required int page,
    required int limit,
  });

  Future<AdminStaffAccountCreatedResponse> create(
    AdminStaffAccountCreateRequest body,
  );

  Future<AdminStaffAccount> changeRole({
    required String userId,
    required StaffRole role,
    required String reason,
  });

  Future<AdminStaffAccount> disable({
    required String userId,
    required String reason,
  });

  Future<AdminStaffAccount> enable({
    required String userId,
    required String reason,
  });

  Future<AdminStaffSessionRevocationResponse> revokeSessions({
    required String userId,
    required String reason,
  });

  Future<AdminStaffSetupLinkResponse> reissueSetupLink({
    required String userId,
    required String reason,
  });
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(
  as: StaffAccountRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
class StaffAccountRemoteDataSourceImpl implements StaffAccountRemoteDataSource {
  StaffAccountRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminStaffAccountPageResponse> list({
    required int page,
    required int limit,
  }) => _api.adminUsers.adminUsersListStaffAccounts(
    pageNumber: page,
    limit: limit,
    sortKey: 'created_at',
    sortingMethod: AdminUsersListAccountDeletionsSortingMethod.desc,
  );

  @override
  Future<AdminStaffAccountCreatedResponse> create(
    AdminStaffAccountCreateRequest body,
  ) => _api.adminUsers.adminUsersCreateStaffAccount(body: body);

  @override
  Future<AdminStaffAccount> changeRole({
    required String userId,
    required StaffRole role,
    required String reason,
  }) => _api.adminUsers.adminUsersChangeStaffRole(
    userId: userId,
    body: AdminStaffRoleChangeRequest(role: role, reason: reason),
  );

  @override
  Future<AdminStaffAccount> disable({
    required String userId,
    required String reason,
  }) => _api.adminUsers.adminUsersDisableStaffAccount(
    userId: userId,
    body: AdminReasonRequest(reason: reason),
  );

  @override
  Future<AdminStaffAccount> enable({
    required String userId,
    required String reason,
  }) => _api.adminUsers.adminUsersEnableStaffAccount(
    userId: userId,
    body: AdminReasonRequest(reason: reason),
  );

  @override
  Future<AdminStaffSessionRevocationResponse> revokeSessions({
    required String userId,
    required String reason,
  }) => _api.adminUsers.adminUsersRevokeStaffSessions(
    userId: userId,
    body: AdminReasonRequest(reason: reason),
  );

  @override
  Future<AdminStaffSetupLinkResponse> reissueSetupLink({
    required String userId,
    required String reason,
  }) => _api.adminUsers.adminUsersReissueStaffSetupLink(
    userId: userId,
    body: AdminReasonRequest(reason: reason),
  );
}
