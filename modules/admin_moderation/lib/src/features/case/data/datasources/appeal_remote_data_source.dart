import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// `admin_reports_decide_appeal`: answers with the response or throws what
/// the generated client throws (a `DioException`).
abstract class AppealRemoteDataSource {
  Future<AdminReportCaseResponse> decideAppeal({
    required String caseId,
    required AdminReportAppealDecisionRequest body,
  });
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(as: AppealRemoteDataSource, env: [AdminBackend.realEnvironment])
class AppealRemoteDataSourceImpl implements AppealRemoteDataSource {
  AppealRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminReportCaseResponse> decideAppeal({
    required String caseId,
    required AdminReportAppealDecisionRequest body,
  }) => _api.adminReports.adminReportsDecideAppeal(caseId: caseId, body: body);
}
