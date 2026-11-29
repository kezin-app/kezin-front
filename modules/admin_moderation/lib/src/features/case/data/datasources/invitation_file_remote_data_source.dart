import 'package:admin_api/admin_api.dart';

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

/// The data source on the generated `/v1/admin` client. Not registered
/// yet: the reports backend does not exist, so
/// `FakeInvitationFileRemoteDataSource` serves
/// [InvitationFileRemoteDataSource]. When the backend exists, register this
/// one (`@Singleton(as: InvitationFileRemoteDataSource)`) and drop the fake.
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
