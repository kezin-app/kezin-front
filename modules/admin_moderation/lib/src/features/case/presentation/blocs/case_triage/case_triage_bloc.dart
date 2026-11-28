import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/triage_case_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'case_triage_event.dart';
part 'case_triage_state.dart';

@injectable
class CaseTriageBloc extends Bloc<CaseTriageEvent, CaseTriageState> {
  CaseTriageBloc(this._triageCaseUseCase) : super(const CaseTriageState()) {
    on<CaseTriageSubmittedEvent>(_triage);
  }

  final TriageCaseUseCase _triageCaseUseCase;

  Future<void> _triage(
    CaseTriageSubmittedEvent event,
    Emitter<CaseTriageState> emit,
  ) async {
    // One request at a time: a second tap while one runs is ignored.
    if (state.status.isLoading) return;
    emit(const CaseTriageState(status: StateStatus.loading()));
    final result = await _triageCaseUseCase(
      TriageCaseParams(
        caseId: event.caseId,
        severity: event.severity,
        note: event.note,
      ),
    );
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(CaseTriageState(status: StateStatus.error(failure))),
      (detail) => emit(
        CaseTriageState(
          status: const StateStatus.success(),
          triaged: detail,
        ),
      ),
    );
  }
}
