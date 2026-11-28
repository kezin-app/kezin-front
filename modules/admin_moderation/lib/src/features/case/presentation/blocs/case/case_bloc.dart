import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/get_case_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'case_event.dart';
part 'case_state.dart';

@injectable
class CaseBloc extends Bloc<CaseEvent, CaseState> {
  CaseBloc(this._getCaseUseCase, {@ignoreParam DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const CaseState()) {
    on<CaseStartedEvent>((event, emit) => _load(emit, event.caseId));
    on<CaseRefreshedEvent>((event, emit) async {
      final caseId = state.caseId;
      if (caseId != null) await _load(emit, caseId);
    });
    on<CaseReplacedEvent>(
      (event, emit) => emit(
        state.copyWith(
          opened: state.opened?.withDetail(event.detail),
        ),
      ),
    );
  }

  final GetCaseUseCase _getCaseUseCase;
  final DateTime Function() _now;

  Future<void> _load(Emitter<CaseState> emit, String caseId) async {
    emit(state.copyWith(status: const StateStatus.loading(), caseId: caseId));
    final result = await _getCaseUseCase(GetCaseParams(caseId));
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (opened) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          opened: opened,
          loadedAt: _now(),
        ),
      ),
    );
  }
}
