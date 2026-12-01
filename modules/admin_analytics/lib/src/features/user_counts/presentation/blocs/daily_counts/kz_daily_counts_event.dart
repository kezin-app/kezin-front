part of 'kz_daily_counts_bloc.dart';

sealed class KzDailyCountsEvent extends Equatable {
  const KzDailyCountsEvent();

  @override
  List<Object?> get props => const [];
}

final class KzDailyCountsStartedEvent extends KzDailyCountsEvent {
  const KzDailyCountsStartedEvent();
}

final class KzDailyCountsRefreshedEvent extends KzDailyCountsEvent {
  const KzDailyCountsRefreshedEvent();
}

final class KzDailyCountsPeriodChangedEvent extends KzDailyCountsEvent {
  const KzDailyCountsPeriodChangedEvent(this.period);

  final AnalyticsPeriod period;

  @override
  List<Object?> get props => [period];
}

final class KzDailyCountsPageChangedEvent extends KzDailyCountsEvent {
  const KzDailyCountsPageChangedEvent(this.page);

  /// 1-based.
  final int page;

  @override
  List<Object?> get props => [page];
}
