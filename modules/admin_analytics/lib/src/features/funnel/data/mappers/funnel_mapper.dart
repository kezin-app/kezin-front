import 'package:admin_analytics/src/common/domain/entities/analytics_category.dart';
import 'package:admin_analytics/src/features/funnel/domain/entities/funnel.dart';
import 'package:admin_api/admin_api.dart' as api;

extension FunnelPlatformParam on AnalyticsPlatform {
  api.ClientPlatform toApi() => switch (this) {
    AnalyticsPlatform.ios => api.ClientPlatform.ios,
    AnalyticsPlatform.android => api.ClientPlatform.android,
    AnalyticsPlatform.web => api.ClientPlatform.web,
  };
}

extension FunnelEventTypeParam on AnalyticsEventType {
  api.EventType toApi() => switch (this) {
    AnalyticsEventType.public => api.EventType.public,
    AnalyticsEventType.private => api.EventType.private,
  };
}

extension CounterNameParam on CounterName {
  api.AdminAnalyticsCounterName toApi() => switch (this) {
    CounterName.screenView => api.AdminAnalyticsCounterName.screenView,
    CounterName.eventView => api.AdminAnalyticsCounterName.eventView,
    CounterName.join => api.AdminAnalyticsCounterName.join,
    CounterName.confirm => api.AdminAnalyticsCounterName.confirm,
    CounterName.attend => api.AdminAnalyticsCounterName.attend,
    CounterName.create => api.AdminAnalyticsCounterName.create,
    CounterName.publish => api.AdminAnalyticsCounterName.publish,
    CounterName.report => api.AdminAnalyticsCounterName.report,
    CounterName.shareOpened => api.AdminAnalyticsCounterName.shareOpened,
  };
}

extension CounterNameMapper on api.AdminAnalyticsCounterName {
  CounterName toEntity() => switch (this) {
    api.AdminAnalyticsCounterName.screenView => CounterName.screenView,
    api.AdminAnalyticsCounterName.eventView => CounterName.eventView,
    api.AdminAnalyticsCounterName.join => CounterName.join,
    api.AdminAnalyticsCounterName.confirm => CounterName.confirm,
    api.AdminAnalyticsCounterName.attend => CounterName.attend,
    api.AdminAnalyticsCounterName.create => CounterName.create,
    api.AdminAnalyticsCounterName.publish => CounterName.publish,
    api.AdminAnalyticsCounterName.report => CounterName.report,
    api.AdminAnalyticsCounterName.shareOpened => CounterName.shareOpened,
  };
}

extension FunnelStepsMapper on api.AdminAnalyticsFunnelSteps {
  FunnelSteps toEntity() =>
      FunnelSteps(view: view, join: join, confirm: confirm, attend: attend);
}

extension FunnelResponseMapper on api.AdminAnalyticsFunnelResponse {
  ({FunnelSteps totals, List<FunnelDay> days}) toEntity() => (
    totals: totals.toEntity(),
    days: [
      for (final entry in days)
        FunnelDay(day: entry.day, steps: entry.steps.toEntity()),
    ],
  );
}

extension CounterPageMapper on api.AdminAnalyticsCounterPageResponse {
  CounterPage toEntity() => CounterPage(
    items: [
      for (final item in items)
        Counter(
          day: item.day,
          name: item.name.toEntity(),
          platform: switch (item.platform) {
            api.AdminAnalyticsCounterPlatform.ios => AnalyticsPlatform.ios,
            api.AdminAnalyticsCounterPlatform.android =>
              AnalyticsPlatform.android,
            api.AdminAnalyticsCounterPlatform.web => AnalyticsPlatform.web,
            null => null,
          },
          appVersion: item.appVersion,
          screen: item.screen,
          categoryId: item.categoryId,
          eventType: switch (item.eventType) {
            api.AdminAnalyticsCounterEventType.public =>
              AnalyticsEventType.public,
            api.AdminAnalyticsCounterEventType.private =>
              AnalyticsEventType.private,
            null => null,
          },
          count: item.count,
        ),
    ],
    page: pagination.page,
    totalPages: pagination.totalPages < 1 ? 1 : pagination.totalPages,
    totalItems: pagination.totalItems,
  );
}
