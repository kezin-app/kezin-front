import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

abstract class AccountDeletionRemoteDataSource {
  Future<AdminAccountDeletionPageResponse> list({
    required int page,
    required int limit,
  });
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(
  as: AccountDeletionRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
class AccountDeletionRemoteDataSourceImpl
    implements AccountDeletionRemoteDataSource {
  AccountDeletionRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminAccountDeletionPageResponse> list({
    required int page,
    required int limit,
  }) => _api.adminUsers.adminUsersListAccountDeletions(
    pageNumber: page,
    limit: limit,
    sortKey: 'due_on',
    sortingMethod: AdminUsersListAccountDeletionsSortingMethod.asc,
  );
}
