import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// `admin_analytics_get_kz_user_count_summary`,
/// `admin_analytics_list_kz_user_counts` and
/// `admin_analytics_export_kz_user_counts`: answers with the generated
/// client's types or throws what it throws (a `DioException`).
abstract class UserCountsRemoteDataSource {
  Future<AdminAnalyticsKzUserCountSummaryResponse> getSummary();

  Future<AdminAnalyticsKzDailyCountPageResponse> listDailyCounts({
    required String from,
    required String to,
    required int pageNumber,
    required int limit,
    required AdminUsersListAccountDeletionsSortingMethod sortingMethod,
  });

  /// The CSV text.
  Future<String> exportCsv({required String from, required String to});
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(
  as: UserCountsRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
class UserCountsRemoteDataSourceImpl implements UserCountsRemoteDataSource {
  UserCountsRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminAnalyticsKzUserCountSummaryResponse> getSummary() =>
      _api.adminAnalytics.adminAnalyticsGetKzUserCountSummary();

  @override
  Future<AdminAnalyticsKzDailyCountPageResponse> listDailyCounts({
    required String from,
    required String to,
    required int pageNumber,
    required int limit,
    required AdminUsersListAccountDeletionsSortingMethod sortingMethod,
  }) => _api.adminAnalytics.adminAnalyticsListKzUserCounts(
    from: from,
    to: to,
    pageNumber: pageNumber,
    limit: limit,
    sortingMethod: sortingMethod,
    sortKey: 'day',
  );

  @override
  Future<String> exportCsv({required String from, required String to}) =>
      _api.adminAnalytics.adminAnalyticsExportKzUserCounts(from: from, to: to);
}
