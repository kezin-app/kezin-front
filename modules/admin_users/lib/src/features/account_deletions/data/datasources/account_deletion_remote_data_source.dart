import 'package:admin_api/admin_api.dart';

abstract class AccountDeletionRemoteDataSource {
  Future<AdminAccountDeletionPageResponse> list({
    required int page,
    required int limit,
  });
}

/// The data source on the generated `/v1/admin` client. Not registered yet:
/// the users backend does not exist, so `FakeAccountDeletionRemoteDataSource`
/// serves [AccountDeletionRemoteDataSource]. When the backend exists,
/// register this one (`@Singleton(as: AccountDeletionRemoteDataSource)`) and
/// drop the fake.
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
