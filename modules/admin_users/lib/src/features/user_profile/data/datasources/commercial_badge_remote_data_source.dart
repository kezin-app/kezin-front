import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

abstract class CommercialBadgeRemoteDataSource {
  Future<AdminUserCommercialBadgeResponse> set({
    required String userId,
    required bool isCommercial,
    required String reason,
  });
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(
  as: CommercialBadgeRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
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
