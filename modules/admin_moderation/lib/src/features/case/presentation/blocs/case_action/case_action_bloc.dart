import 'package:admin_moderation/src/features/case/domain/entities/applied_action.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/apply_action_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/apply_user_action_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/get_action_access_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'case_action_event.dart';
part 'case_action_state.dart';

@injectable
class CaseActionBloc extends Bloc<CaseActionEvent, CaseActionState> {
  CaseActionBloc(
    this._applyActionUseCase,
    this._applyUserActionUseCase,
    this._getActionAccessUseCase,
  ) : super(const CaseActionState()) {
    on<CaseActionSubmittedEvent>(_apply);
    on<CaseActionUserStartedEvent>(_start);
    on<CaseActionUserSubmittedEvent>(_applyOnUser);
    on<CaseActionResetEvent>((event, emit) => emit(const CaseActionState()));
  }

  final ApplyActionUseCase _applyActionUseCase;
  final ApplyUserActionUseCase _applyUserActionUseCase;
  final GetActionAccessUseCase _getActionAccessUseCase;

  Future<void> _start(
    CaseActionUserStartedEvent event,
    Emitter<CaseActionState> emit,
  ) async {
    final result = await _getActionAccessUseCase(const NoParams());
    if (emit.isDone) return;
    emit(CaseActionState(canApply: result.getOrElse(() => false)));
  }

  Future<void> _applyOnUser(
    CaseActionUserSubmittedEvent event,
    Emitter<CaseActionState> emit,
  ) async {
    if (state.status.isLoading) return;
    final registered = state.registeredCaseId;
    emit(
      CaseActionState(
        status: const StateStatus.loading(),
        registeredCaseId: registered,
      ),
    );
    final result = await _applyUserActionUseCase(
      event.params.forCase(registered),
    );
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(
        CaseActionState(
          status: StateStatus.error(failure),
          registeredCaseId: registered,
        ),
      ),
      (outcome) {
        final failure = outcome.failure;
        emit(
          CaseActionState(
            status: failure == null
                ? const StateStatus.success()
                : StateStatus.error(failure),
            applied: outcome.applied,
            registeredCaseId: outcome.caseId,
          ),
        );
      },
    );
  }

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
