part of 'metrics_bloc.dart';

final class MetricsState extends Equatable {
  const MetricsState({
    required this.period,
    this.status = const StateStatus.initial(),
    this.filters = const MetricsFilters(),
    this.weekly = const [],
    this.events = const [],
    this.page = 1,
    this.totalPages = 1,
    this.totalItems = 0,
    this.lastRecalculatedAt,
    this.access = const AnalyticsAccess.readOnly(),
    this.loaded = false,
  });

  final StateStatus status;
  final AnalyticsPeriod period;
  final MetricsFilters filters;

  /// The weeks of the period, newest first, as the server counted them.
  final List<WeeklyMetric> weekly;

  /// The loaded page of events; it stays while a reload runs or fails.
  final List<EventMetric> events;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  /// When the server last recalculated the figures (BRQ-13 S8 step 4).
  final DateTime? lastRecalculatedAt;

  /// What the signed-in role may do; read only until the first load.
  final AnalyticsAccess access;

  /// Whether a load has finished once.
  final bool loaded;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  MetricsState copyWith({
    StateStatus? status,
    AnalyticsPeriod? period,
    MetricsFilters? filters,
    List<WeeklyMetric>? weekly,
    List<EventMetric>? events,
    int? page,
    int? totalPages,
    int? totalItems,
    DateTime? lastRecalculatedAt,
    bool clearLastRecalculatedAt = false,
    AnalyticsAccess? access,
    bool? loaded,
  }) => MetricsState(
    status: status ?? this.status,
    period: period ?? this.period,
    filters: filters ?? this.filters,
    weekly: weekly ?? this.weekly,
    events: events ?? this.events,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    totalItems: totalItems ?? this.totalItems,
    lastRecalculatedAt: clearLastRecalculatedAt
        ? null
        : (lastRecalculatedAt ?? this.lastRecalculatedAt),
    access: access ?? this.access,
    loaded: loaded ?? this.loaded,
  );

  @override
  List<Object?> get props => [
    status,
    period,
    filters,
    weekly,
    events,
    page,
    totalPages,
    totalItems,
    lastRecalculatedAt,
    access,
    loaded,
  ];
}
