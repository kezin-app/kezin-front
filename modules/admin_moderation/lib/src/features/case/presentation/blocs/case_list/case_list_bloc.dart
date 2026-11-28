import 'package:admin_moderation/src/features/case/domain/entities/case_list_item.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_cases_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'case_list_event.dart';
part 'case_list_state.dart';

/// One list of cases: the members of a group or the prior cases of a party.
/// The screen creates one per list and names it by [CaseListStartedEvent].
@injectable
class CaseListBloc extends Bloc<CaseListEvent, CaseListState> {
  CaseListBloc(this._listCasesUseCase, {@ignoreParam DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const CaseListState()) {
    on<CaseListStartedEvent>((event, emit) {
      _query = event.query;
      _excludeCaseId = event.excludeCaseId;
      return _load(emit, 1);
    });
    on<CaseListRefreshedEvent>((event, emit) => _load(emit, state.page));
    on<CaseListPageChangedEvent>((event, emit) => _load(emit, event.page));
  }

  final ListCasesUseCase _listCasesUseCase;
  final DateTime Function() _now;
  CaseListQuery? _query;
  String? _excludeCaseId;

  /// Tells the newest request from an older one still in flight.
  int _request = 0;

  Future<void> _load(Emitter<CaseListState> emit, int page) async {
    final query = _query;
    if (query == null) return;
    final id = ++_request;
    final previousPage = state.page;
    emit(state.copyWith(status: const StateStatus.loading(), page: page));
    final result = await _listCasesUseCase(
      ListCasesParams(
        query: query,
        page: page,
        excludeCaseId: _excludeCaseId,
      ),
    );
    if (id != _request || emit.isDone) return;
    result.fold(
      (failure) => emit(
        state.copyWith(status: StateStatus.error(failure), page: previousPage),
      ),
      (loaded) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          items: loaded.items,
          page: loaded.page,
          totalPages: loaded.totalPages,
          totalItems: loaded.totalItems,
          loadedAt: _now(),
        ),
      ),
    );
  }
}
