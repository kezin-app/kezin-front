import 'package:admin_api/admin_api.dart';

/// The two legal-hold operations. Throws what the generated client throws.
abstract class LegalHoldRemoteDataSource {
  Future<AdminLegalHoldResponse> place({
    required String userId,
    required String reason,
  });

  Future<AdminLegalHoldResponse> release({
    required String userId,
    required String holdId,
    required String reason,
  });
}

/// The data source on the generated `/v1/admin` client. Not registered yet:
/// the users backend does not exist, so `FakeLegalHoldRemoteDataSource`
/// serves [LegalHoldRemoteDataSource]. When the backend exists, register this
/// one (`@Singleton(as: LegalHoldRemoteDataSource)`) and drop the fake.
class LegalHoldRemoteDataSourceImpl implements LegalHoldRemoteDataSource {
  LegalHoldRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminLegalHoldResponse> place({
    required String userId,
    required String reason,
  }) => _api.adminUsers.adminUsersCreateLegalHold(
    userId: userId,
    body: AdminLegalHoldCreateRequest(reason: reason, caseId: null),
  );

  @override
  Future<AdminLegalHoldResponse> release({
    required String userId,
    required String holdId,
    required String reason,
  }) => _api.adminUsers.adminUsersReleaseLegalHold(
    userId: userId,
    holdId: holdId,
    body: AdminReasonRequest(reason: reason),
  );
}
