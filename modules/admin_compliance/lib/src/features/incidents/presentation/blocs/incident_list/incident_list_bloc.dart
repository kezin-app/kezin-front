import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/list_incidents_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'incident_list_event.dart';
part 'incident_list_state.dart';

/// The incident list (BRQ-13 S5): one page at a time, sorted by discovery
/// time or authority deadline, narrowed by status. The server sorts.
@injectable
class IncidentListBloc extends Bloc<IncidentListEvent, IncidentListState> {
  IncidentListBloc(this._listIncidentsUseCase)
    : super(const IncidentListState()) {
    on<IncidentListStartedEvent>((event, emit) => _load(emit, state.query));
    on<IncidentListRefreshedEvent>(
      (event, emit) => _load(emit, state.query, refreshing: true),
    );
    on<IncidentListPageChangedEvent>(
      (event, emit) => _load(
        emit,
        IncidentListQuery(
          page: event.page,
          status: state.query.status,
          sortKey: state.query.sortKey,
          ascending: state.query.ascending,
        ),
      ),
    );
    on<IncidentListStatusChangedEvent>(
      (event, emit) => _load(
        emit,
        IncidentListQuery(
          status: event.status,
          sortKey: state.query.sortKey,
          ascending: state.query.ascending,
        ),
      ),
    );
    on<IncidentListSortChangedEvent>(_onSort);
  }

  final ListIncidentsUseCase _listIncidentsUseCase;

  /// Tells the newest request from an older one still in flight.
  int _request = 0;

  Future<void> _onSort(
    IncidentListSortChangedEvent event,
    Emitter<IncidentListState> emit,
  ) {
    final current = state.query;
    // Choosing the sorted column again reverses it; a new column starts with
    // the newest or the most urgent first.
    final ascending = current.sortKey == event.sortKey
        ? !current.ascending
        : event.sortKey == IncidentSortKey.authorityDueAt;
    return _load(
      emit,
      IncidentListQuery(
        status: current.status,
        sortKey: event.sortKey,
        ascending: ascending,
      ),
    );
  }

  Future<void> _load(
    Emitter<IncidentListState> emit,
    IncidentListQuery query, {
    bool refreshing = false,
  }) async {
    final id = ++_request;
    final previous = state;
    emit(
      state.copyWith(
        status: const StateStatus.loading(),
        refreshing: refreshing,
        query: query,
      ),
    );
    final result = await _listIncidentsUseCase(query);
    if (id != _request || emit.isDone) return;
    result.fold(
      (failure) => emit(
        previous.copyWith(
          refreshing: false,
          status: StateStatus.error(failure),
          query: query,
        ),
      ),
      (loaded) => emit(
        state.copyWith(
          refreshing: false,
          status: const StateStatus.success(),
          items: loaded.items,
          query: IncidentListQuery(
            page: loaded.page,
            status: query.status,
            sortKey: query.sortKey,
            ascending: query.ascending,
          ),
          totalPages: loaded.totalPages,
          totalItems: loaded.totalItems,
        ),
      ),
    );
  }
}
