import 'package:admin_analytics/src/common/domain/entities/analytics_category.dart';
import 'package:admin_analytics/src/features/metrics/domain/entities/metrics_overview.dart';
import 'package:admin_api/admin_api.dart' as api;

extension MetricsEventTypeMapper on api.EventType {
  AnalyticsEventType toEntity() => switch (this) {
    api.EventType.public => AnalyticsEventType.public,
    api.EventType.private => AnalyticsEventType.private,
  };
}

extension MetricsEventTypeParam on AnalyticsEventType {
  api.EventType toApi() => switch (this) {
    AnalyticsEventType.public => api.EventType.public,
    AnalyticsEventType.private => api.EventType.private,
  };
}

extension MetricsRecordingStatusMapper on api.RecordingStatus {
  MetricsRecordingStatus toEntity() => switch (this) {
    api.RecordingStatus.pending => MetricsRecordingStatus.pending,
    api.RecordingStatus.recorded => MetricsRecordingStatus.recorded,
    api.RecordingStatus.notRecorded => MetricsRecordingStatus.notRecorded,
  };
}

extension MetricsRecordingStatusParam on MetricsRecordingStatus {
  api.RecordingStatus toApi() => switch (this) {
    MetricsRecordingStatus.pending => api.RecordingStatus.pending,
    MetricsRecordingStatus.recorded => api.RecordingStatus.recorded,
    MetricsRecordingStatus.notRecorded => api.RecordingStatus.notRecorded,
  };
}

extension MetricsExportBlockParam on MetricsExportBlock {
  api.AdminAnalyticsExportMetricsBlock toApi() => switch (this) {
    MetricsExportBlock.weekly => api.AdminAnalyticsExportMetricsBlock.weekly,
    MetricsExportBlock.events => api.AdminAnalyticsExportMetricsBlock.events,
  };
}

extension WeeklyMetricPageMapper on api.AdminAnalyticsWeeklyMetricPageResponse {
  WeeklyMetricsPage toEntity() => WeeklyMetricsPage(
    items: [
      for (final item in items)
        WeeklyMetric(
          weekStart: DateTime.parse(item.weekStart),
          attended: item.weeklyAttendedParticipations,
        ),
    ],
    lastRecalculatedAt: lastRecalculatedAt,
  );
}

extension EventMetricPageMapper on api.AdminAnalyticsEventMetricPageResponse {
  EventMetricsPage toEntity() => EventMetricsPage(
    items: [
      for (final item in items)
        EventMetric(
          eventId: item.eventId,
          type: item.type.toEntity(),
          category: AnalyticsCategory(
            id: item.category.id,
            name: item.category.name,
          ),
          startAt: item.startAt,
          recordingStatus: item.recordingStatus.toEntity(),
          participantRecords: item.participantRecords,
          confirmations: item.confirmations,
          attendanceRatePercent: item.attendanceRatePercent,
          participantsAtStart: item.participantsAtStart,
          capacity: item.capacity,
          fillRatePercent: item.fillRatePercent,
        ),
    ],
    lastRecalculatedAt: lastRecalculatedAt,
    page: pagination.page,
    totalPages: pagination.totalPages < 1 ? 1 : pagination.totalPages,
    totalItems: pagination.totalItems,
  );
}
