import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// `admin_reports_get_invitation_file` and
/// `admin_reports_resolve_invitation_file`: answers with the response or
/// throws what the generated client throws (a `DioException`).
abstract class InvitationFileRemoteDataSource {
  Future<AdminReportInvitationFileResponse> getFile(String groupId);

  Future<AdminReportInvitationFileResponse> resolve({
    required String groupId,
    required AdminReportInvitationFileResolveRequest body,
  });
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(
  as: InvitationFileRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
class InvitationFileRemoteDataSourceImpl
    implements InvitationFileRemoteDataSource {
  InvitationFileRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminReportInvitationFileResponse> getFile(String groupId) =>
      _api.adminReports.adminReportsGetInvitationFile(groupId: groupId);

  @override
  Future<AdminReportInvitationFileResponse> resolve({
    required String groupId,
    required AdminReportInvitationFileResolveRequest body,
  }) => _api.adminReports.adminReportsResolveInvitationFile(
    groupId: groupId,
    body: body,
  );
}
