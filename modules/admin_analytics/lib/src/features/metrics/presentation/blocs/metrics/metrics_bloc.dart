import 'package:admin_analytics/src/common/domain/entities/analytics_access.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/common/domain/usecases/get_analytics_access_use_case.dart';
import 'package:admin_analytics/src/features/metrics/domain/entities/metrics_overview.dart';
import 'package:admin_analytics/src/features/metrics/domain/usecases/get_metrics_use_case.dart';
import 'package:admin_analytics/src/features/metrics/domain/usecases/list_event_metrics_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'metrics_event.dart';
part 'metrics_state.dart';

/// The metrics screen of a period (BRQ-13 S8): the weeks and the events with
/// the filters of the per-event tables. A new period or filter reads the
/// three blocks again; a page change reads the events only.
@injectable
class MetricsBloc extends Bloc<MetricsEvent, MetricsState> {
  MetricsBloc(
    this._getMetricsUseCase,
    this._listEventMetricsUseCase,
    GetAnalyticsAccessUseCase getAnalyticsAccess, {
    @ignoreParam DateTime Function()? now,
  }) : super(
         MetricsState(
           period: AnalyticsPeriod.lastDays((now ?? DateTime.now)(), 28),
           access: getAnalyticsAccess(),
         ),
       ) {
    on<MetricsStartedEvent>((event, emit) => _load(emit));
    on<MetricsRefreshedEvent>((event, emit) => _reload(emit));
    on<MetricsPeriodChangedEvent>(
      (event, emit) => _load(emit, period: event.period),
    );
    on<MetricsFiltersChangedEvent>(
      (event, emit) => _load(emit, filters: event.filters),
    );
    on<MetricsEventsPageChangedEvent>(
      (event, emit) => _loadPage(emit, event.page),
    );
  }

  final GetMetricsUseCase _getMetricsUseCase;
  final ListEventMetricsUseCase _listEventMetricsUseCase;

  /// Tells the newest request from an older one still in flight.
  int _request = 0;

  /// Reads the current page again: the events alone when a page after the
  /// first is shown, else the three blocks.
  Future<void> _reload(Emitter<MetricsState> emit) =>
      state.page > 1 ? _loadPage(emit, state.page) : _load(emit);

  /// Reads the three blocks for the period and filters (the first page of
  /// events).
  Future<void> _load(
    Emitter<MetricsState> emit, {
    AnalyticsPeriod? period,
    MetricsFilters? filters,
  }) async {
    final id = ++_request;
    final previous = state;
    final next = state.copyWith(
      status: const StateStatus.loading(),
      period: period,
      filters: filters,
    );
    emit(next);
    final result = await _getMetricsUseCase(
      GetMetricsParams(period: next.period, filters: next.filters),
    );
    if (id != _request || emit.isDone) return;
    result.fold(
      (failure) => emit(
        // The figures of the same period and filters stay on screen; those
        // of another period or filters would be taken for the new ones.
        next.period == previous.period && next.filters == previous.filters
            ? previous.copyWith(status: StateStatus.error(failure))
            : MetricsState(
                status: StateStatus.error(failure),
                period: next.period,
                filters: next.filters,
                access: previous.access,
              ),
      ),
      (overview) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          weekly: overview.weekly.items,
          events: overview.events.items,
          page: overview.events.page,
          totalPages: overview.events.totalPages,
          totalItems: overview.events.totalItems,
          lastRecalculatedAt: overview.lastRecalculatedAt,
          clearLastRecalculatedAt: overview.lastRecalculatedAt == null,
          access: overview.access,
          loaded: true,
        ),
      ),
    );
  }

  /// Reads one page of the events for the period and filters on screen.
  Future<void> _loadPage(Emitter<MetricsState> emit, int page) async {
    final id = ++_request;
    final previous = state;
    emit(state.copyWith(status: const StateStatus.loading()));
    final result = await _listEventMetricsUseCase(
      ListEventMetricsParams(
        period: previous.period,
        filters: previous.filters,
        page: page,
      ),
    );
    if (id != _request || emit.isDone) return;
    result.fold(
      (failure) => emit(previous.copyWith(status: StateStatus.error(failure))),
      (events) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          events: events.items,
          page: events.page,
          totalPages: events.totalPages,
          totalItems: events.totalItems,
        ),
      ),
    );
  }
}
