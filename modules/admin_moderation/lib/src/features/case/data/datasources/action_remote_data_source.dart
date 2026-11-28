import 'package:admin_api/admin_api.dart';

/// `admin_reports_create_action`: answers with the response or throws what
/// the generated client throws (a `DioException`).
abstract class ActionRemoteDataSource {
  Future<AdminReportActionResponse> createAction(
    AdminReportActionCreateRequest request,
  );
}

/// The data source on the generated `/v1/admin` client. Not registered
/// yet: the reports backend does not exist, so `FakeActionRemoteDataSource`
/// serves [ActionRemoteDataSource]. When the backend exists, register this
/// one (`@Singleton(as: ActionRemoteDataSource)`) and drop the fake.
class ActionRemoteDataSourceImpl implements ActionRemoteDataSource {
  ActionRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminReportActionResponse> createAction(
    AdminReportActionCreateRequest request,
  ) => _api.adminReports.adminReportsCreateAction(body: request);
}
