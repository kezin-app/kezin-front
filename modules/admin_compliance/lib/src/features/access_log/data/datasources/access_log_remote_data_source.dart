import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// `admin_audits_list_access_entries`: answers with the generated client's
/// types or throws what it throws (a `DioException`).
abstract class AccessLogRemoteDataSource {
  Future<AdminAuditAccessEntryPageResponse> list({
    required int pageNumber,
    required int limit,
    String? actorId,
    String? objectType,
    String? objectId,
    AdminAuditAccessKind? accessKind,
    String? from,
    String? to,
  });
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(
  as: AccessLogRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
class AccessLogRemoteDataSourceImpl implements AccessLogRemoteDataSource {
  AccessLogRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminAuditAccessEntryPageResponse> list({
    required int pageNumber,
    required int limit,
    String? actorId,
    String? objectType,
    String? objectId,
    AdminAuditAccessKind? accessKind,
    String? from,
    String? to,
  }) => _api.adminAudits.adminAuditsListAccessEntries(
    pageNumber: pageNumber,
    limit: limit,
    actorId: actorId,
    objectType: objectType,
    objectId: objectId,
    accessKind: accessKind,
    from: from,
    to: to,
  );
}
