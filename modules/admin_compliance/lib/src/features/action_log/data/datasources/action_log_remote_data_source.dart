import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// `admin_audits_list_action_entries` and `admin_audits_get_action_entry`:
/// answers with the generated client's types or throws what it throws (a
/// `DioException`).
abstract class ActionLogRemoteDataSource {
  Future<AdminAuditActionEntryPageResponse> list({
    required int pageNumber,
    required int limit,
    String? actorId,
    String? action,
    String? module,
    String? objectType,
    String? objectId,
    String? caseId,
    bool? isEmergency,
    String? from,
    String? to,
  });

  Future<AdminAuditActionEntry> get(String entryId);
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(
  as: ActionLogRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
class ActionLogRemoteDataSourceImpl implements ActionLogRemoteDataSource {
  ActionLogRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminAuditActionEntryPageResponse> list({
    required int pageNumber,
    required int limit,
    String? actorId,
    String? action,
    String? module,
    String? objectType,
    String? objectId,
    String? caseId,
    bool? isEmergency,
    String? from,
    String? to,
  }) => _api.adminAudits.adminAuditsListActionEntries(
    pageNumber: pageNumber,
    limit: limit,
    actorId: actorId,
    action: action,
    module: module,
    objectType: objectType,
    objectId: objectId,
    caseId: caseId,
    isEmergency: isEmergency,
    from: from,
    to: to,
  );

  @override
  Future<AdminAuditActionEntry> get(String entryId) =>
      _api.adminAudits.adminAuditsGetActionEntry(entryId: entryId);
}
