part of 'report_case_bloc.dart';

@freezed
sealed class ReportCaseState with _$ReportCaseState {
  const factory ReportCaseState({
    @Default(StateStatus.initial()) StateStatus status,

    /// Retry after a failed load is running: the error stays on screen
    /// with its Retry button loading.
    @Default(false) bool retrying,
    ReportCase? reportCase,
  }) = _ReportCaseState;
}
