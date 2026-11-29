part of 'police_report_bloc.dart';

sealed class PoliceReportEvent extends Equatable {
  const PoliceReportEvent();

  @override
  List<Object?> get props => const [];
}

/// Record the police report in [request].
final class PoliceReportSubmittedEvent extends PoliceReportEvent {
  const PoliceReportSubmittedEvent(this.request);

  final PoliceReportRequest request;

  @override
  List<Object?> get props => [request];
}
