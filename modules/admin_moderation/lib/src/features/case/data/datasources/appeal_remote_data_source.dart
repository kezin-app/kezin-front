import 'package:admin_api/admin_api.dart';

/// `admin_reports_decide_appeal`: answers with the response or throws what
/// the generated client throws (a `DioException`).
abstract class AppealRemoteDataSource {
  Future<AdminReportCaseResponse> decideAppeal({
    required String caseId,
    required AdminReportAppealDecisionRequest body,
  });
}

/// The data source on the generated `/v1/admin` client. Not registered
/// yet: the reports backend does not exist, so `FakeAppealRemoteDataSource`
/// serves [AppealRemoteDataSource]. When the backend exists, register this
/// one (`@Singleton(as: AppealRemoteDataSource)`) and drop the fake.
class AppealRemoteDataSourceImpl implements AppealRemoteDataSource {
  AppealRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminReportCaseResponse> decideAppeal({
    required String caseId,
    required AdminReportAppealDecisionRequest body,
  }) => _api.adminReports.adminReportsDecideAppeal(caseId: caseId, body: body);
}
