part of 'metrics_export_bloc.dart';

final class MetricsExportState extends Equatable {
  const MetricsExportState({
    this.status = const StateStatus.initial(),
    this.block,
  });

  final StateStatus status;

  /// The block of the running or last export.
  final MetricsExportBlock? block;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, block];
}
