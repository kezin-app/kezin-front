part of 'funnel_bloc.dart';

final class FunnelState extends Equatable {
  const FunnelState({
    required this.period,
    this.status = const StateStatus.initial(),
    this.filters = const FunnelFilters(),
    this.totals,
    this.days = const [],
    this.access = const AnalyticsAccess.readOnly(),
    this.loaded = false,
  });

  final StateStatus status;
  final AnalyticsPeriod period;
  final FunnelFilters filters;

  /// The sums of the period as the server added them; null before the first
  /// load.
  final FunnelSteps? totals;

  /// The days of the period, oldest first.
  final List<FunnelDay> days;
  final AnalyticsAccess access;
  final bool loaded;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  FunnelState copyWith({
    StateStatus? status,
    AnalyticsPeriod? period,
    FunnelFilters? filters,
    FunnelSteps? totals,
    List<FunnelDay>? days,
    AnalyticsAccess? access,
    bool? loaded,
  }) => FunnelState(
    status: status ?? this.status,
    period: period ?? this.period,
    filters: filters ?? this.filters,
    totals: totals ?? this.totals,
    days: days ?? this.days,
    access: access ?? this.access,
    loaded: loaded ?? this.loaded,
  );

  @override
  List<Object?> get props => [
    status,
    period,
    filters,
    totals,
    days,
    access,
    loaded,
  ];
}
