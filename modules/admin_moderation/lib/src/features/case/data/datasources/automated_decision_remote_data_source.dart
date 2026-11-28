import 'package:admin_api/admin_api.dart';

/// `admin_reports_list_automated_decisions`: answers with the response or
/// throws what the generated client throws (a `DioException`).
abstract class AutomatedDecisionRemoteDataSource {
  Future<AdminReportAutomatedDecisionPageResponse> listForUser(String userId);
}

/// The data source on the generated `/v1/admin` client. Not registered
/// yet: the reports backend does not exist, so
/// `FakeAutomatedDecisionRemoteDataSource` serves
/// [AutomatedDecisionRemoteDataSource]. When the backend exists, register
/// this one (`@Singleton(as: AutomatedDecisionRemoteDataSource)`) and drop
/// the fake.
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
