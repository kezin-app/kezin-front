part of 'report_case_bloc.dart';

@freezed
sealed class ReportCaseState with _$ReportCaseState {
  const factory ReportCaseState({
    @Default(StateStatus.initial()) StateStatus status,
    ReportCase? reportCase,
  }) = _ReportCaseState;
}
