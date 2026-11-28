import 'package:admin_moderation/src/features/case/domain/entities/applied_action.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/apply_action_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'case_action_event.dart';
part 'case_action_state.dart';

@injectable
class CaseActionBloc extends Bloc<CaseActionEvent, CaseActionState> {
  CaseActionBloc(this._applyActionUseCase) : super(const CaseActionState()) {
    on<CaseActionSubmittedEvent>(_apply);
    on<CaseActionResetEvent>((event, emit) => emit(const CaseActionState()));
  }

  final ApplyActionUseCase _applyActionUseCase;

  Future<void> _apply(
    CaseActionSubmittedEvent event,
    Emitter<CaseActionState> emit,
  ) async {
    // One request at a time: a second tap while one runs is ignored.
    if (state.status.isLoading) return;
    emit(const CaseActionState(status: StateStatus.loading()));
    final result = await _applyActionUseCase(event.params);
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(CaseActionState(status: StateStatus.error(failure))),
      (applied) => emit(
        CaseActionState(
          status: const StateStatus.success(),
          applied: applied,
        ),
      ),
    );
  }
}
