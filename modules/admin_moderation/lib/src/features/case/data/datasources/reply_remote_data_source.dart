import 'package:admin_api/admin_api.dart';

/// `admin_reports_list_reply_templates` and `admin_reports_reply_to_case`:
/// answers with the response or throws what the generated client throws (a
/// `DioException`).
abstract class ReplyRemoteDataSource {
  /// The templates of [purpose], in the server's order.
  Future<AdminReportReplyTemplatePageResponse> listTemplates(
    AdminReportTemplatePurpose purpose,
  );

  Future<AdminReportCaseResponse> replyToCase({
    required String caseId,
    required AdminReportReplyRequest body,
  });
}

/// The data source on the generated `/v1/admin` client. Not registered
/// yet: the reports backend does not exist, so `FakeReplyRemoteDataSource`
/// serves [ReplyRemoteDataSource]. When the backend exists, register this
/// one (`@Singleton(as: ReplyRemoteDataSource)`) and drop the fake.
class ReplyRemoteDataSourceImpl implements ReplyRemoteDataSource {
  ReplyRemoteDataSourceImpl(this._api);

  /// The most templates one call returns (the contract's `limit` maximum).
  static const templateLimit = 100;

  final AdminApi _api;

  @override
  Future<AdminReportReplyTemplatePageResponse> listTemplates(
    AdminReportTemplatePurpose purpose,
  ) => _api.adminReports.adminReportsListReplyTemplates(
    limit: templateLimit,
    purpose: purpose,
  );

  @override
  Future<AdminReportCaseResponse> replyToCase({
    required String caseId,
    required AdminReportReplyRequest body,
  }) => _api.adminReports.adminReportsReplyToCase(caseId: caseId, body: body);
}
