import 'package:admin_compliance/src/features/action_log/domain/entities/action_log_entry.dart';
import 'package:admin_compliance/src/features/action_log/domain/entities/action_log_filter.dart';
import 'package:admin_compliance/src/features/action_log/domain/usecases/list_action_log_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'action_log_event.dart';
part 'action_log_state.dart';

/// The action log (BRQ-13 R6): newest first, one page at a time, narrowed by
/// the filters.
@injectable
class ActionLogBloc extends Bloc<ActionLogEvent, ActionLogState> {
  ActionLogBloc(this._listActionLogUseCase) : super(const ActionLogState()) {
    on<ActionLogStartedEvent>(
      (event, emit) => _load(emit, 1, state.filter),
    );
    on<ActionLogRefreshedEvent>(
      (event, emit) => _load(emit, state.page, state.filter, refreshing: true),
    );
    on<ActionLogPageChangedEvent>(
      (event, emit) => _load(emit, event.page, state.filter),
    );
    on<ActionLogFilterChangedEvent>(
      (event, emit) => _load(emit, 1, event.filter),
    );
  }

  final ListActionLogUseCase _listActionLogUseCase;

  /// Tells the newest request from an older one still in flight.
  int _request = 0;

  Future<void> _load(
    Emitter<ActionLogState> emit,
    int page,
    ActionLogFilter filter, {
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
    final result = await _listActionLogUseCase(
      ListActionLogParams(filter: filter, page: page),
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
        ),
      ),
    );
  }
}
