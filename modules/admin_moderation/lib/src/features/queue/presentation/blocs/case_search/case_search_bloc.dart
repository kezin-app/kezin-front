import 'package:admin_moderation/src/features/queue/domain/usecases/find_case_by_number_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'case_search_event.dart';
part 'case_search_state.dart';

@injectable
class CaseSearchBloc extends Bloc<CaseSearchEvent, CaseSearchState> {
  CaseSearchBloc(this._findCaseByNumberUseCase)
    : super(const CaseSearchState()) {
    on<CaseSearchSubmittedEvent>(_search);
  }

  final FindCaseByNumberUseCase _findCaseByNumberUseCase;

  Future<void> _search(
    CaseSearchSubmittedEvent event,
    Emitter<CaseSearchState> emit,
  ) async {
    // One search at a time.
    if (state.status.isLoading) return;
    emit(const CaseSearchState(status: StateStatus.loading()));
    final result = await _findCaseByNumberUseCase(
      FindCaseByNumberParams(event.caseNumber),
    );
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(CaseSearchState(status: StateStatus.error(failure))),
      (caseId) => emit(
        CaseSearchState(
          status: const StateStatus.success(),
          caseId: caseId,
        ),
      ),
    );
  }
}
