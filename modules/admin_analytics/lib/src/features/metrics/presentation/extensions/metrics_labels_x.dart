import 'package:admin_analytics/gen/l10n/admin_analytics_localizations.dart';
import 'package:admin_analytics/src/features/metrics/domain/entities/metrics_overview.dart';

extension MetricsRecordingStatusLabelX on MetricsRecordingStatus {
  String label(AdminAnalyticsLocalizations l10n) => switch (this) {
    MetricsRecordingStatus.pending => l10n.metricsRecordingPending,
    MetricsRecordingStatus.recorded => l10n.metricsRecordingRecorded,
    MetricsRecordingStatus.notRecorded => l10n.metricsRecordingNotRecorded,
  };
}
