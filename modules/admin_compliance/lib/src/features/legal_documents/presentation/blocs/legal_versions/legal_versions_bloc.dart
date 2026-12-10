import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/list_legal_versions_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'legal_versions_event.dart';
part 'legal_versions_state.dart';

/// Every version of every legal document (BRQ-14 4.6): one page at a time,
/// narrowed by type and state.
@injectable
class LegalVersionsBloc extends Bloc<LegalVersionsEvent, LegalVersionsState> {
  LegalVersionsBloc(this._listLegalVersionsUseCase)
    : super(const LegalVersionsState()) {
    on<LegalVersionsStartedEvent>(
      (event, emit) => _load(emit, 1, state.filter),
    );
    on<LegalVersionsRefreshedEvent>(
      (event, emit) => _load(emit, state.page, state.filter, refreshing: true),
    );
    on<LegalVersionsPageChangedEvent>(
      (event, emit) => _load(emit, event.page, state.filter),
    );
    on<LegalVersionsFilterChangedEvent>(
      (event, emit) => _load(emit, 1, event.filter),
    );
  }

  final ListLegalVersionsUseCase _listLegalVersionsUseCase;

  /// Tells the newest request from an older one still in flight.
  int _request = 0;

  Future<void> _load(
    Emitter<LegalVersionsState> emit,
    int page,
    LegalVersionFilter filter, {
    bool refreshing = false,
  }) async {
    final id = ++_request;
    final previous = state;
    emit(
      state.copyWith(
        status: const StateStatus.loading(),
        refreshing: refreshing,
        page: page,
        filter: filter,
      ),
    );
    final result = await _listLegalVersionsUseCase(
      ListLegalVersionsParams(filter: filter, page: page),
    );
    if (id != _request || emit.isDone) return;
    result.fold(
      (failure) => emit(
        previous.copyWith(
          refreshing: false,
          status: StateStatus.error(failure),
          filter: filter,
        ),
      ),
      (loaded) => emit(
        state.copyWith(
          refreshing: false,
          status: const StateStatus.success(),
          items: loaded.items,
          page: loaded.page,
          totalPages: loaded.totalPages,
          totalItems: loaded.totalItems,
          canWrite: loaded.canWrite,
        ),
      ),
    );
  }
}
