import 'package:admin_api/admin_api.dart';

/// The four stop-word operations of `/v1/admin/reports/stop-words`: answers
/// with the generated client's types or throws what it throws (a
/// `DioException`).
abstract class StopWordRemoteDataSource {
  Future<AdminReportStopWordPageResponse> list({
    required int pageNumber,
    required int limit,
    required AdminUsersListAccountDeletionsSortingMethod sortingMethod,
    required String sortKey,
    AdminReportStopWordLanguage? language,
    AdminReportStopWordSeverity? severity,
  });

  Future<AdminReportStopWord> create(AdminReportStopWordCreateRequest body);

  Future<AdminReportStopWord> update({
    required String stopWordId,
    required AdminReportStopWordUpdateRequest body,
  });

  Future<AdminReportStopWord> archive({
    required String stopWordId,
    required AdminReportReasonRequest body,
  });
}

/// The data source on the generated `/v1/admin` client. Not registered yet:
/// the reports backend does not serve the stop-word operations, so
/// `FakeStopWordRemoteDataSource` serves [StopWordRemoteDataSource]. When the
/// backend exists, register this one
/// (`@Singleton(as: StopWordRemoteDataSource)`) and drop the fake.
class StopWordRemoteDataSourceImpl implements StopWordRemoteDataSource {
  StopWordRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminReportStopWordPageResponse> list({
    required int pageNumber,
    required int limit,
    required AdminUsersListAccountDeletionsSortingMethod sortingMethod,
    required String sortKey,
    AdminReportStopWordLanguage? language,
    AdminReportStopWordSeverity? severity,
  }) => _api.adminReports.adminReportsListStopWords(
    pageNumber: pageNumber,
    limit: limit,
    sortingMethod: sortingMethod,
    sortKey: sortKey,
    language: language,
    severity: severity,
  );

  @override
  Future<AdminReportStopWord> create(
    AdminReportStopWordCreateRequest body,
  ) => _api.adminReports.adminReportsCreateStopWord(body: body);

  @override
  Future<AdminReportStopWord> update({
    required String stopWordId,
    required AdminReportStopWordUpdateRequest body,
  }) => _api.adminReports.adminReportsUpdateStopWord(
    stopWordId: stopWordId,
    body: body,
  );

  @override
  Future<AdminReportStopWord> archive({
    required String stopWordId,
    required AdminReportReasonRequest body,
  }) => _api.adminReports.adminReportsArchiveStopWord(
    stopWordId: stopWordId,
    body: body,
  );
}
