part of 'police_report_bloc.dart';

final class PoliceReportState extends Equatable {
  const PoliceReportState({
    this.status = const StateStatus.initial(),
    this.recorded,
  });

  final StateStatus status;

  /// What the last successful recording left behind.
  final RecordedPoliceReport? recorded;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, recorded];
}
