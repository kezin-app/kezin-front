part of 'kz_user_counts_export_bloc.dart';

sealed class KzUserCountsExportEvent extends Equatable {
  const KzUserCountsExportEvent();

  @override
  List<Object?> get props => const [];
}

final class KzUserCountsExportRequestedEvent extends KzUserCountsExportEvent {
  const KzUserCountsExportRequestedEvent(this.period);

  final AnalyticsPeriod period;

  @override
  List<Object?> get props => [period];
}
