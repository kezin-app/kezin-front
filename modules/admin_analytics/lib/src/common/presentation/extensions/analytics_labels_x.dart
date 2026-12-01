import 'package:admin_analytics/gen/l10n/admin_analytics_localizations.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_category.dart';

extension AnalyticsEventTypeLabelX on AnalyticsEventType {
  String label(AdminAnalyticsLocalizations l10n) => switch (this) {
    AnalyticsEventType.public => l10n.analyticsEventTypePublic,
    AnalyticsEventType.private => l10n.analyticsEventTypePrivate,
  };
}

extension AnalyticsPlatformLabelX on AnalyticsPlatform {
  String label(AdminAnalyticsLocalizations l10n) => switch (this) {
    AnalyticsPlatform.ios => l10n.analyticsPlatformIos,
    AnalyticsPlatform.android => l10n.analyticsPlatformAndroid,
    AnalyticsPlatform.web => l10n.analyticsPlatformWeb,
  };
}
