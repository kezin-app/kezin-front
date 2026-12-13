import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// `admin_reports_create_action`: answers with the response or throws what
/// the generated client throws (a `DioException`).
abstract class ActionRemoteDataSource {
  Future<AdminReportActionResponse> createAction(
    AdminReportActionCreateRequest request,
  );

  /// `admin_reports_get_action`.
  Future<AdminReportActionResponse> getAction(String actionId);
}

/// The data source on the generated `/v1/admin` client.
@LazySingleton(as: ActionRemoteDataSource)
class ActionRemoteDataSourceImpl implements ActionRemoteDataSource {
  ActionRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminReportActionResponse> createAction(
    AdminReportActionCreateRequest request,
  ) => _api.adminReports.adminReportsCreateAction(body: request);

  @override
  Future<AdminReportActionResponse> getAction(String actionId) =>
      _api.adminReports.adminReportsGetAction(moderationActionId: actionId);
}
