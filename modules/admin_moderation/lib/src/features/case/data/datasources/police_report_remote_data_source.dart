import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// `admin_reports_record_police_report`: answers with the record or throws
/// what the generated client throws (a `DioException`).
abstract class PoliceReportRemoteDataSource {
  Future<AdminReportPoliceReport> record({
    required String caseId,
    required AdminReportPoliceReportRequest body,
  });
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(
  as: PoliceReportRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
class PoliceReportRemoteDataSourceImpl implements PoliceReportRemoteDataSource {
  PoliceReportRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminReportPoliceReport> record({
    required String caseId,
    required AdminReportPoliceReportRequest body,
  }) => _api.adminReports.adminReportsRecordPoliceReport(
    caseId: caseId,
    body: body,
  );
}
