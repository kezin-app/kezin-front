import 'package:admin_api/admin_api.dart';

abstract class CommercialBadgeRemoteDataSource {
  Future<AdminUserCommercialBadgeResponse> set({
    required String userId,
    required bool isCommercial,
    required String reason,
  });
}

/// The data source on the generated `/v1/admin` client. Not registered yet:
/// the users backend does not exist, so `FakeCommercialBadgeRemoteDataSource`
/// serves [CommercialBadgeRemoteDataSource]. When the backend exists,
/// register this one (`@Singleton(as: CommercialBadgeRemoteDataSource)`) and
/// drop the fake.
class CommercialBadgeRemoteDataSourceImpl
    implements CommercialBadgeRemoteDataSource {
  CommercialBadgeRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminUserCommercialBadgeResponse> set({
    required String userId,
    required bool isCommercial,
    required String reason,
  }) => _api.adminUsers.adminUsersSetCommercialBadge(
    userId: userId,
    body: AdminUserCommercialBadgeRequest(
      isCommercial: isCommercial,
      reason: reason,
    ),
  );
}
