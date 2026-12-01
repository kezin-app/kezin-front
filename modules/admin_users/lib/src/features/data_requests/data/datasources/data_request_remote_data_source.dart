import 'package:admin_api/admin_api.dart';

/// The four operations of the data-subject requests of a user. Throws what
/// the generated client throws (a `DioException`).
abstract class DataRequestRemoteDataSource {
  Future<AdminDataSubjectRequestPageResponse> list({
    required String userId,
    required int page,
    required int limit,
  });

  Future<AdminDataSubjectRequestResponse> create({
    required String userId,
    required AdminDataSubjectRequestCreateRequest body,
  });

  Future<AdminDataSubjectRequestResponse> verify({
    required String userId,
    required String requestId,
    required String code,
  });

  Future<AdminDataSubjectRequestResponse> execute({
    required String userId,
    required String requestId,
  });
}

/// The data source on the generated `/v1/admin` client. Not registered yet:
/// the users backend does not exist, so `FakeDataRequestRemoteDataSource`
/// serves [DataRequestRemoteDataSource]. When the backend exists, register
/// this one (`@Singleton(as: DataRequestRemoteDataSource)`) and drop the
/// fake.
class DataRequestRemoteDataSourceImpl implements DataRequestRemoteDataSource {
  DataRequestRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminDataSubjectRequestPageResponse> list({
    required String userId,
    required int page,
    required int limit,
  }) => _api.adminUsers.adminUsersListDataSubjectRequests(
    userId: userId,
    pageNumber: page,
    limit: limit,
    sortKey: 'created_at',
    sortingMethod: AdminUsersListAccountDeletionsSortingMethod.desc,
  );

  @override
  Future<AdminDataSubjectRequestResponse> create({
    required String userId,
    required AdminDataSubjectRequestCreateRequest body,
  }) => _api.adminUsers.adminUsersCreateDataSubjectRequest(
    userId: userId,
    body: body,
  );

  @override
  Future<AdminDataSubjectRequestResponse> verify({
    required String userId,
    required String requestId,
    required String code,
  }) => _api.adminUsers.adminUsersVerifyDataSubjectRequest(
    userId: userId,
    requestId: requestId,
    body: AdminDataSubjectRequestVerifyRequest(code: code),
  );

  @override
  Future<AdminDataSubjectRequestResponse> execute({
    required String userId,
    required String requestId,
  }) => _api.adminUsers.adminUsersExecuteDataSubjectRequest(
    userId: userId,
    requestId: requestId,
  );
}
