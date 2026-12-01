import 'package:admin_api/admin_api.dart';

/// `admin_analytics_get_funnel` and `admin_analytics_list_counters`: answers
/// with the generated client's types or throws what it throws (a
/// `DioException`).
abstract class FunnelRemoteDataSource {
  Future<AdminAnalyticsFunnelResponse> getFunnel({
    required String from,
    required String to,
    ClientPlatform? platform,
    String? categoryId,
    EventType? eventType,
  });

  Future<AdminAnalyticsCounterPageResponse> listCounters({
    required String from,
    required String to,
    required int pageNumber,
    required int limit,
    required String sortKey,
    required AdminUsersListAccountDeletionsSortingMethod sortingMethod,
    AdminAnalyticsCounterName? name,
    ClientPlatform? platform,
  });
}

/// The data source on the generated `/v1/admin` client. Not registered yet:
/// the analytics backend does not serve the funnel, so
/// `FakeFunnelRemoteDataSource` serves [FunnelRemoteDataSource]. When the
/// backend exists, register this one
/// (`@Singleton(as: FunnelRemoteDataSource)`) and drop the fake.
class FunnelRemoteDataSourceImpl implements FunnelRemoteDataSource {
  FunnelRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminAnalyticsFunnelResponse> getFunnel({
    required String from,
    required String to,
    ClientPlatform? platform,
    String? categoryId,
    EventType? eventType,
  }) => _api.adminAnalytics.adminAnalyticsGetFunnel(
    from: from,
    to: to,
    platform: platform,
    categoryId: categoryId,
    eventType: eventType,
  );

  @override
  Future<AdminAnalyticsCounterPageResponse> listCounters({
    required String from,
    required String to,
    required int pageNumber,
    required int limit,
    required String sortKey,
    required AdminUsersListAccountDeletionsSortingMethod sortingMethod,
    AdminAnalyticsCounterName? name,
    ClientPlatform? platform,
  }) => _api.adminAnalytics.adminAnalyticsListCounters(
    from: from,
    to: to,
    pageNumber: pageNumber,
    limit: limit,
    sortKey: sortKey,
    sortingMethod: sortingMethod,
    name: name,
    platform: platform,
  );
}
