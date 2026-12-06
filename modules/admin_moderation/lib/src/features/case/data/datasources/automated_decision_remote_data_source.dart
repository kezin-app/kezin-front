import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// `admin_reports_list_automated_decisions`: answers with the response or
/// throws what the generated client throws (a `DioException`).
abstract class AutomatedDecisionRemoteDataSource {
  Future<AdminReportAutomatedDecisionPageResponse> listForUser(String userId);
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(
  as: AutomatedDecisionRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
class AutomatedDecisionRemoteDataSourceImpl
    implements AutomatedDecisionRemoteDataSource {
  AutomatedDecisionRemoteDataSourceImpl(this._api);

  /// The most decisions one call returns (the contract's `limit` maximum).
  static const limit = 100;

  final AdminApi _api;

  @override
  Future<AdminReportAutomatedDecisionPageResponse> listForUser(
    String userId,
  ) => _api.adminReports.adminReportsListAutomatedDecisions(
    userId: userId,
    limit: limit,
  );
}
