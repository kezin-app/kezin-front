import 'package:admin_api/admin_api.dart';

/// `admin_reports_register_case`: answers with the registered case or
/// throws what the generated client throws (a `DioException`).
abstract class CaseRegistrationRemoteDataSource {
  Future<AdminReportCaseRegisteredResponse> register(
    AdminReportCaseRegisterRequest body,
  );
}

/// The data source on the generated `/v1/admin` client. Not registered
/// yet: the reports backend does not exist, so
/// `FakeCaseRegistrationRemoteDataSource` serves
/// [CaseRegistrationRemoteDataSource]. When the backend exists, register
/// this one (`@Singleton(as: CaseRegistrationRemoteDataSource)`) and drop
/// the fake.
class CaseRegistrationRemoteDataSourceImpl
    implements CaseRegistrationRemoteDataSource {
  CaseRegistrationRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminReportCaseRegisteredResponse> register(
    AdminReportCaseRegisterRequest body,
  ) => _api.adminReports.adminReportsRegisterCase(body: body);
}
