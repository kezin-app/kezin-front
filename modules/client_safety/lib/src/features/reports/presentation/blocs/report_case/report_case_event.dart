part of 'report_case_bloc.dart';

@freezed
sealed class ReportCaseEvent with _$ReportCaseEvent {
  const factory ReportCaseEvent.started() = ReportCaseStarted;
}
