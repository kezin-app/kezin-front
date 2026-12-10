import 'package:admin_compliance/src/features/access_log/domain/entities/access_log_entry.dart';
import 'package:admin_compliance/src/features/access_log/domain/entities/access_log_filter.dart';
import 'package:admin_compliance/src/features/access_log/domain/usecases/list_access_log_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'access_log_event.dart';
part 'access_log_state.dart';

/// The access log (BRQ-13 R7): newest first, one page at a time, narrowed by
/// the filters. Every load is a read of the log, which the server logs.
@injectable
class AccessLogBloc extends Bloc<AccessLogEvent, AccessLogState> {
  AccessLogBloc(this._listAccessLogUseCase) : super(const AccessLogState()) {
    on<AccessLogStartedEvent>(
      (event, emit) => _load(emit, 1, state.filter),
    );
    on<AccessLogRefreshedEvent>(
      (event, emit) => _load(emit, state.page, state.filter, refreshing: true),
    );
    on<AccessLogPageChangedEvent>(
      (event, emit) => _load(emit, event.page, state.filter),
    );
    on<AccessLogFilterChangedEvent>(
      (event, emit) => _load(emit, 1, event.filter),
    );
  }

  final ListAccessLogUseCase _listAccessLogUseCase;

  /// Tells the newest request from an older one still in flight.
  int _request = 0;

  Future<void> _load(
    Emitter<AccessLogState> emit,
    int page,
    AccessLogFilter filter, {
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
    final result = await _listAccessLogUseCase(
      ListAccessLogParams(filter: filter, page: page),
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
