import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// `admin_reports_register_case`: answers with the registered case or
/// throws what the generated client throws (a `DioException`).
abstract class CaseRegistrationRemoteDataSource {
  Future<AdminReportCaseRegisteredResponse> register(
    AdminReportCaseRegisterRequest body,
  );
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(
  as: CaseRegistrationRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
class CaseRegistrationRemoteDataSourceImpl
    implements CaseRegistrationRemoteDataSource {
  CaseRegistrationRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminReportCaseRegisteredResponse> register(
    AdminReportCaseRegisterRequest body,
  ) => _api.adminReports.adminReportsRegisterCase(body: body);
}
