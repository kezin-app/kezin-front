import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// `admin_reports_resolve_age_check`: answers with the suspension or throws
/// what the generated client throws (a `DioException`).
abstract class AgeCheckRemoteDataSource {
  Future<AdminReportActionResponse> resolve({
    required String actionId,
    required AdminReportAgeCheckRequest body,
  });
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(
  as: AgeCheckRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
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
