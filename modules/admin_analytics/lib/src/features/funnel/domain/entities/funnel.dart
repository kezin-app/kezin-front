import 'package:admin_analytics/src/common/domain/entities/analytics_access.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_category.dart';
import 'package:equatable/equatable.dart';

/// The name of a daily counter (BRQ-14 4.7).
enum CounterName {
  screenView,
  eventView,
  join,
  confirm,
  attend,
  create,
  publish,
  report,
  shareOpened,
}

/// The sums of the four funnel counters: counters, not people (BRQ-14 R13).
class FunnelSteps extends Equatable {
  const FunnelSteps({
    required this.view,
    required this.join,
    required this.confirm,
    required this.attend,
  });

  final int view;
  final int join;
  final int confirm;

  /// Participant Attendance Records only; the Organizer's automatic record is
  /// not counted (BRQ-14 R13).
  final int attend;

  @override
  List<Object?> get props => [view, join, confirm, attend];
}

class FunnelDay extends Equatable {
  const FunnelDay({required this.day, required this.steps});

  /// `YYYY-MM-DD`, Asia/Almaty.
  final String day;
  final FunnelSteps steps;

  @override
  List<Object?> get props => [day, steps];
}

/// The filters of the funnel (BRQ-14 S4); a null value does not narrow.
class FunnelFilters extends Equatable {
  const FunnelFilters({this.platform, this.categoryId, this.eventType});

  final AnalyticsPlatform? platform;
  final String? categoryId;
  final AnalyticsEventType? eventType;

  FunnelFilters copyWith({
    AnalyticsPlatform? platform,
    bool clearPlatform = false,
    String? categoryId,
    bool clearCategory = false,
    AnalyticsEventType? eventType,
    bool clearEventType = false,
  }) => FunnelFilters(
    platform: clearPlatform ? null : (platform ?? this.platform),
    categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
    eventType: clearEventType ? null : (eventType ?? this.eventType),
  );

  @override
  List<Object?> get props => [platform, categoryId, eventType];
}

/// The funnel of a period per day and in total, with what the role may do.
class Funnel extends Equatable {
  const Funnel({
    required this.totals,
    required this.days,
    required this.access,
  });

  final FunnelSteps totals;
  final List<FunnelDay> days;
  final AnalyticsAccess access;

  @override
  List<Object?> get props => [totals, days, access];
}

/// The filters of the counters table.
class CounterFilters extends Equatable {
  const CounterFilters({this.name, this.platform});

  final CounterName? name;
  final AnalyticsPlatform? platform;

  CounterFilters copyWith({
    CounterName? name,
    bool clearName = false,
    AnalyticsPlatform? platform,
    bool clearPlatform = false,
  }) => CounterFilters(
    name: clearName ? null : (name ?? this.name),
    platform: clearPlatform ? null : (platform ?? this.platform),
  );

  @override
  List<Object?> get props => [name, platform];
}

/// What the counters table is sorted by (BRQ-14 S4 step 3).
enum CounterSortKey { day, count }

/// One row of `analytics_daily_counters`: an aggregate with no user, device
/// or session identifier (BRQ-14 S4 step 2; BRQ-13 R14).
class Counter extends Equatable {
  const Counter({
    required this.day,
    required this.name,
    required this.count,
    this.platform,
    this.appVersion,
    this.screen,
    this.categoryId,
    this.eventType,
  });

  final String day;
  final CounterName name;
  final AnalyticsPlatform? platform;
  final String? appVersion;
  final String? screen;
  final String? categoryId;
  final AnalyticsEventType? eventType;
  final int count;

  @override
  List<Object?> get props => [
    day,
    name,
    platform,
    appVersion,
    screen,
    categoryId,
    eventType,
    count,
  ];
}

class CounterPage extends Equatable {
  const CounterPage({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalItems,
  });

  final List<Counter> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  @override
  List<Object?> get props => [items, page, totalPages, totalItems];
}
