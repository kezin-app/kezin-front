part of 'kz_daily_counts_bloc.dart';

final class KzDailyCountsState extends Equatable {
  const KzDailyCountsState({
    required this.period,
    this.status = const StateStatus.initial(),
    this.items = const [],
    this.page = 1,
    this.totalPages = 1,
    this.totalItems = 0,
  });

  final StateStatus status;
  final AnalyticsPeriod period;

  /// The loaded page; it stays while a reload runs or fails.
  final List<KzDailyCount> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  KzDailyCountsState copyWith({
    StateStatus? status,
    AnalyticsPeriod? period,
    List<KzDailyCount>? items,
    int? page,
    int? totalPages,
    int? totalItems,
  }) => KzDailyCountsState(
    status: status ?? this.status,
    period: period ?? this.period,
    items: items ?? this.items,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    totalItems: totalItems ?? this.totalItems,
  );

  @override
  List<Object?> get props => [
    status,
    period,
    items,
    page,
    totalPages,
    totalItems,
  ];
}
