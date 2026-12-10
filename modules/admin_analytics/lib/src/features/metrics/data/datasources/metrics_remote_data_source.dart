import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// `admin_analytics_list_weekly_metrics`, `admin_analytics_list_event_metrics`
/// and `admin_analytics_export_metrics`: answers with the generated client's
/// types or throws what it throws (a `DioException`).
abstract class MetricsRemoteDataSource {
  Future<AdminAnalyticsWeeklyMetricPageResponse> listWeekly({
    required String from,
    required String to,
    required int limit,
  });

  Future<AdminAnalyticsEventMetricPageResponse> listEvents({
    required String from,
    required String to,
    required int pageNumber,
    required int limit,
    EventType? eventType,
    String? categoryId,
    RecordingStatus? recordingStatus,
  });

  /// The CSV text.
  Future<String> exportCsv({
    required AdminAnalyticsExportMetricsBlock block,
    required String from,
    required String to,
    EventType? eventType,
    String? categoryId,
  });
}

/// The data source on the generated `/v1/admin` client.
@LazySingleton(as: MetricsRemoteDataSource)
class MetricsRemoteDataSourceImpl implements MetricsRemoteDataSource {
  MetricsRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminAnalyticsWeeklyMetricPageResponse> listWeekly({
    required String from,
    required String to,
    required int limit,
  }) => _api.adminAnalytics.adminAnalyticsListWeeklyMetrics(
    from: from,
    to: to,
    limit: limit,
  );

  @override
  Future<AdminAnalyticsEventMetricPageResponse> listEvents({
    required String from,
    required String to,
    required int pageNumber,
    required int limit,
    EventType? eventType,
    String? categoryId,
    RecordingStatus? recordingStatus,
  }) => _api.adminAnalytics.adminAnalyticsListEventMetrics(
    from: from,
    to: to,
    pageNumber: pageNumber,
    limit: limit,
    eventType: eventType,
    categoryId: categoryId,
    recordingStatus: recordingStatus,
  );

  @override
  Future<String> exportCsv({
    required AdminAnalyticsExportMetricsBlock block,
    required String from,
    required String to,
    EventType? eventType,
    String? categoryId,
  }) => _api.adminAnalytics.adminAnalyticsExportMetrics(
    block: block,
    from: from,
    to: to,
    eventType: eventType,
    categoryId: categoryId,
  );
}
