import 'package:admin_api/admin_api.dart';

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
}

/// The data source on the generated `/v1/admin` client. Not registered yet:
/// the incidents backend does not exist, so `FakeIncidentRemoteDataSource`
/// serves [IncidentRemoteDataSource]. When the backend exists, register this
/// one (`@LazySingleton(as: IncidentRemoteDataSource)`) and drop the fake.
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
}
