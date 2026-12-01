part of 'metrics_export_bloc.dart';

sealed class MetricsExportEvent extends Equatable {
  const MetricsExportEvent();

  @override
  List<Object?> get props => const [];
}

final class MetricsExportRequestedEvent extends MetricsExportEvent {
  const MetricsExportRequestedEvent(this.request);

  final MetricsExportRequest request;

  @override
  List<Object?> get props => [request];
}
