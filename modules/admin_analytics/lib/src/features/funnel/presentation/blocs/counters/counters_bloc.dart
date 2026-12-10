import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/features/funnel/domain/entities/funnel.dart';
import 'package:admin_analytics/src/features/funnel/domain/usecases/list_counters_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'counters_event.dart';
part 'counters_state.dart';

/// The table of daily counters (BRQ-14 S4 step 3): one page at a time,
/// sortable by day and count.
@injectable
class CountersBloc extends Bloc<CountersEvent, CountersState> {
  CountersBloc(
    this._listCountersUseCase, {
    @ignoreParam DateTime Function()? now,
  }) : super(
         CountersState(
           period: AnalyticsPeriod.lastDays((now ?? DateTime.now)(), 28),
         ),
       ) {
    on<CountersStartedEvent>(
      (event, emit) => _load(emit, page: 1),
    );
    on<CountersRefreshedEvent>(
      // The Refresh button of the screen shows the progress; the rows on
      // screen stay without a second progress line over the table.
      (event, emit) => _load(
        emit,
        page: state.page,
        quiet: state.items.isNotEmpty && state.failure == null,
      ),
    );
    on<CountersPeriodChangedEvent>(
      (event, emit) => _load(emit, period: event.period, page: 1),
    );
    on<CountersFiltersChangedEvent>(
      (event, emit) => _load(emit, filters: event.filters, page: 1),
    );
    on<CountersSortChangedEvent>(
      (event, emit) => _load(
        emit,
        sortKey: event.key,
        // Choosing the sorted column again flips the direction; a new column
        // starts with the newest or the largest first.
        ascending: event.key == state.sortKey && !state.ascending,
        page: 1,
      ),
    );
    on<CountersPageChangedEvent>(
      (event, emit) => _load(emit, page: event.page),
    );
  }

  final ListCountersUseCase _listCountersUseCase;

  /// Tells the newest request from an older one still in flight.
  int _request = 0;

  Future<void> _load(
    Emitter<CountersState> emit, {
    required int page,
    AnalyticsPeriod? period,
    CounterFilters? filters,
    CounterSortKey? sortKey,
    bool? ascending,
    bool quiet = false,
  }) async {
    final id = ++_request;
    final previous = state;
    final next = state.copyWith(
      status: quiet ? state.status : const StateStatus.loading(),
      period: period,
      filters: filters,
      sortKey: sortKey,
      ascending: ascending,
      page: page,
    );
    emit(next);
    final result = await _listCountersUseCase(
      ListCountersParams(
        period: next.period,
        filters: next.filters,
        sortKey: next.sortKey,
        ascending: next.ascending,
        page: page,
      ),
    );
    if (id != _request || emit.isDone) return;
    result.fold(
      (failure) => emit(
        previous.copyWith(
          status: StateStatus.error(failure),
          period: next.period,
          filters: next.filters,
          sortKey: next.sortKey,
          ascending: next.ascending,
        ),
      ),
      (loaded) => emit(
        state.copyWith(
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
