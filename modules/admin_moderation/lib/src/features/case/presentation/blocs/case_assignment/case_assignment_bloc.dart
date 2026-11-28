import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/assign_case_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'case_assignment_event.dart';
part 'case_assignment_state.dart';

@injectable
class CaseAssignmentBloc
    extends Bloc<CaseAssignmentEvent, CaseAssignmentState> {
  CaseAssignmentBloc(this._assignCaseUseCase)
    : super(const CaseAssignmentState()) {
    on<CaseAssignmentRequestedEvent>(_assign);
  }

  final AssignCaseUseCase _assignCaseUseCase;

  Future<void> _assign(
    CaseAssignmentRequestedEvent event,
    Emitter<CaseAssignmentState> emit,
  ) async {
    // One request at a time: a second tap while one runs is ignored.
    if (state.status.isLoading) return;
    emit(const CaseAssignmentState(status: StateStatus.loading()));
    final result = await _assignCaseUseCase(
      AssignCaseParams(caseId: event.caseId, assignee: event.assignee),
    );
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(
        CaseAssignmentState(status: StateStatus.error(failure)),
      ),
      (detail) => emit(
        CaseAssignmentState(
          status: const StateStatus.success(),
          assigned: detail,
        ),
      ),
    );
  }
}
