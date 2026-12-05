import 'package:admin_api/admin_api.dart';
import 'package:admin_users/src/features/user_search/data/models/user_search_remote_request.dart';
import 'package:injectable/injectable.dart';

/// `admin_users_list_users`: answers with the page or throws what the
/// generated client throws (a `DioException`).
abstract class UserSearchRemoteDataSource {
  Future<AdminUserPageResponse> listUsers(UserSearchRemoteRequest request);
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(
  as: UserSearchRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
class UserSearchRemoteDataSourceImpl implements UserSearchRemoteDataSource {
  UserSearchRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminUserPageResponse> listUsers(UserSearchRemoteRequest request) =>
      _api.adminUsers.adminUsersListUsers(
        pageNumber: request.pageNumber,
        limit: request.limit,
        sortKey: request.sortKey,
        sortingMethod: request.sortingMethod,
        q: request.q,
        searchBy: request.searchBy,
        status: request.status,
      );
}
