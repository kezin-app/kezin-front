import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/case/data/models/case_list_remote_request.dart';
import 'package:injectable/injectable.dart';

/// `admin_reports_get_case`, `admin_reports_list_cases` and
/// `admin_reports_assign_case`: answers with the response or throws what
/// the generated client throws (a `DioException`).
abstract class CaseRemoteDataSource {
  Future<AdminReportCaseResponse> getCase(String caseId);

  Future<AdminReportCasePageResponse> listCases(CaseListRemoteRequest request);

  Future<AdminReportCaseResponse> assignCase({
    required String caseId,
    required String? assigneeStaffId,
  });

  Future<AdminReportCaseResponse> triageCase({
    required String caseId,
    required AdminReportSeverity severity,
    required String? note,
  });
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(as: CaseRemoteDataSource, env: [AdminBackend.realEnvironment])
class CaseRemoteDataSourceImpl implements CaseRemoteDataSource {
  CaseRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminReportCaseResponse> getCase(String caseId) =>
      _api.adminReports.adminReportsGetCase(caseId: caseId);

  @override
  Future<AdminReportCasePageResponse> listCases(
    CaseListRemoteRequest request,
  ) => _api.adminReports.adminReportsListCases(
    pageNumber: request.pageNumber,
    limit: request.limit,
    caseGroupId: request.caseGroupId,
    reporterUserId: request.reporterUserId,
    targetOwnerUserId: request.targetOwnerUserId,
  );

  @override
  Future<AdminReportCaseResponse> assignCase({
    required String caseId,
    required String? assigneeStaffId,
  }) => _api.adminReports.adminReportsAssignCase(
    caseId: caseId,
    body: AdminReportAssignRequest(assigneeStaffId: assigneeStaffId),
  );

  @override
  Future<AdminReportCaseResponse> triageCase({
    required String caseId,
    required AdminReportSeverity severity,
    required String? note,
  }) => _api.adminReports.adminReportsTriageCase(
    caseId: caseId,
    body: AdminReportTriageRequest(severity: severity, note: note),
  );
}
