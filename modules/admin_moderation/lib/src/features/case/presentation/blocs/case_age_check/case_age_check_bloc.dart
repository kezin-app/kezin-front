import 'package:admin_moderation/src/features/case/domain/entities/age_check_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/applied_action.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/resolve_age_check_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'case_age_check_event.dart';
part 'case_age_check_state.dart';

@injectable
class CaseAgeCheckBloc extends Bloc<CaseAgeCheckEvent, CaseAgeCheckState> {
  CaseAgeCheckBloc(this._resolveAgeCheckUseCase)
    : super(const CaseAgeCheckState()) {
    on<CaseAgeCheckSubmittedEvent>(_resolve);
    on<CaseAgeCheckResetEvent>(
      (event, emit) => emit(const CaseAgeCheckState()),
    );
  }

  final ResolveAgeCheckUseCase _resolveAgeCheckUseCase;

  Future<void> _resolve(
    CaseAgeCheckSubmittedEvent event,
    Emitter<CaseAgeCheckState> emit,
  ) async {
    // One request at a time: a second tap while one runs is ignored.
    if (state.status.isLoading) return;
    emit(const CaseAgeCheckState(status: StateStatus.loading()));
    final result = await _resolveAgeCheckUseCase(event.request);
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(CaseAgeCheckState(status: StateStatus.error(failure))),
      (applied) => emit(
        CaseAgeCheckState(
          status: const StateStatus.success(),
          applied: applied,
        ),
      ),
    );
  }
}
