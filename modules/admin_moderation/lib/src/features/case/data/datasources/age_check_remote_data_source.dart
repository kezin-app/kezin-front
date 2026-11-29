import 'package:admin_api/admin_api.dart';

/// `admin_reports_resolve_age_check`: answers with the suspension or throws
/// what the generated client throws (a `DioException`).
abstract class AgeCheckRemoteDataSource {
  Future<AdminReportActionResponse> resolve({
    required String actionId,
    required AdminReportAgeCheckRequest body,
  });
}

/// The data source on the generated `/v1/admin` client. Not registered
/// yet: the reports backend does not exist, so
/// `FakeAgeCheckRemoteDataSource` serves [AgeCheckRemoteDataSource]. When
/// the backend exists, register this one
/// (`@Singleton(as: AgeCheckRemoteDataSource)`) and drop the fake.
class AgeCheckRemoteDataSourceImpl implements AgeCheckRemoteDataSource {
  AgeCheckRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminReportActionResponse> resolve({
    required String actionId,
    required AdminReportAgeCheckRequest body,
  }) => _api.adminReports.adminReportsResolveAgeCheck(
    moderationActionId: actionId,
    body: body,
  );
}
