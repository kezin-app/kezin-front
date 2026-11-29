import 'package:admin_api/admin_api.dart';

/// `admin_reports_record_police_report`: answers with the record or throws
/// what the generated client throws (a `DioException`).
abstract class PoliceReportRemoteDataSource {
  Future<AdminReportPoliceReport> record({
    required String caseId,
    required AdminReportPoliceReportRequest body,
  });
}

/// The data source on the generated `/v1/admin` client. Not registered
/// yet: the reports backend does not exist, so
/// `FakePoliceReportRemoteDataSource` serves
/// [PoliceReportRemoteDataSource]. When the backend exists, register this
/// one (`@Singleton(as: PoliceReportRemoteDataSource)`) and drop the fake.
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
