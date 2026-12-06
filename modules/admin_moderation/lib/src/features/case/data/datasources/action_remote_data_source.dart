import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// `admin_reports_create_action`: answers with the response or throws what
/// the generated client throws (a `DioException`).
abstract class ActionRemoteDataSource {
  Future<AdminReportActionResponse> createAction(
    AdminReportActionCreateRequest request,
  );
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(as: ActionRemoteDataSource, env: [AdminBackend.realEnvironment])
class ActionRemoteDataSourceImpl implements ActionRemoteDataSource {
  ActionRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminReportActionResponse> createAction(
    AdminReportActionCreateRequest request,
  ) => _api.adminReports.adminReportsCreateAction(body: request);
}
