import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_case.dart';
import 'package:client_safety/src/features/reports/domain/usecases/get_report_case_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'report_case_bloc.freezed.dart';
part 'report_case_event.dart';
part 'report_case_state.dart';

/// One case of the user (BRQ-11 S2 step 2).
@injectable
class ReportCaseBloc extends Bloc<ReportCaseEvent, ReportCaseState> {
  ReportCaseBloc(@factoryParam this.caseId, this._get)
    : super(const ReportCaseState()) {
    on<ReportCaseStarted>(_onStarted, transformer: restartable());
  }

  final String caseId;
  final GetReportCaseUseCase _get;

  Future<void> _onStarted(
    ReportCaseStarted event,
    Emitter<ReportCaseState> emit,
  ) async {
    // A retry keeps the error on screen; its Retry button shows the load.
    emit(
      state.status.isError
          ? state.copyWith(retrying: true)
          : state.copyWith(status: const StateStatus.loading()),
    );
    final result = await _get(caseId);
    result.fold(
      (failure) => emit(
        state.copyWith(status: StateStatus.error(failure), retrying: false),
      ),
      (value) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          retrying: false,
          reportCase: value,
        ),
      ),
    );
  }
}
