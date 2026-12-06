import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// The incident operations: answers with the generated client's types or
/// throws what it throws (a `DioException`).
abstract class IncidentRemoteDataSource {
  /// `admin_incidents_list_incidents`.
  Future<AdminIncidentPageResponse> list({
    required int pageNumber,
    required int limit,
    required AdminUsersListAccountDeletionsSortingMethod sortingMethod,
    required String sortKey,
    AdminIncidentStatus? status,
  });

  /// `admin_incidents_create_incident`.
  Future<AdminIncidentResponse> create(AdminIncidentCreateRequest body);

  /// `admin_incidents_get_incident`.
  Future<AdminIncidentResponse> get(String incidentId);

  /// `admin_incidents_record_step`.
  Future<AdminIncidentResponse> recordStep(
    String incidentId,
    AdminIncidentStepCreateRequest body,
  );

  /// `admin_incidents_get_authority_notice`.
  Future<AdminIncidentAuthorityNoticeResponse> authorityNotice(
    String incidentId,
  );

  /// `admin_incidents_notify_users`.
  Future<AdminIncidentResponse> notifyUsers(
    String incidentId,
    AdminIncidentUserNoticeRequest body,
  );

  /// `admin_incidents_close_incident`.
  Future<AdminIncidentResponse> close(
    String incidentId,
    AdminIncidentCloseRequest body,
  );
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(
  as: IncidentRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
class IncidentRemoteDataSourceImpl implements IncidentRemoteDataSource {
  IncidentRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminIncidentPageResponse> list({
    required int pageNumber,
    required int limit,
    required AdminUsersListAccountDeletionsSortingMethod sortingMethod,
    required String sortKey,
    AdminIncidentStatus? status,
  }) => _api.adminIncidents.adminIncidentsListIncidents(
    pageNumber: pageNumber,
    limit: limit,
    sortingMethod: sortingMethod,
    sortKey: sortKey,
    status: status,
  );

  @override
  Future<AdminIncidentResponse> create(AdminIncidentCreateRequest body) =>
      _api.adminIncidents.adminIncidentsCreateIncident(body: body);

  @override
  Future<AdminIncidentResponse> get(String incidentId) =>
      _api.adminIncidents.adminIncidentsGetIncident(incidentId: incidentId);

  @override
  Future<AdminIncidentResponse> recordStep(
    String incidentId,
    AdminIncidentStepCreateRequest body,
  ) => _api.adminIncidents.adminIncidentsRecordStep(
    incidentId: incidentId,
    body: body,
  );

  @override
  Future<AdminIncidentAuthorityNoticeResponse> authorityNotice(
    String incidentId,
  ) => _api.adminIncidents.adminIncidentsGetAuthorityNotice(
    incidentId: incidentId,
  );

  @override
  Future<AdminIncidentResponse> notifyUsers(
    String incidentId,
    AdminIncidentUserNoticeRequest body,
  ) => _api.adminIncidents.adminIncidentsNotifyUsers(
    incidentId: incidentId,
    body: body,
  );

  @override
  Future<AdminIncidentResponse> close(
    String incidentId,
    AdminIncidentCloseRequest body,
  ) => _api.adminIncidents.adminIncidentsCloseIncident(
    incidentId: incidentId,
    body: body,
  );
}
