import 'package:admin_analytics/src/common/domain/entities/analytics_access.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/common/domain/usecases/get_analytics_access_use_case.dart';
import 'package:admin_analytics/src/features/funnel/domain/entities/funnel.dart';
import 'package:admin_analytics/src/features/funnel/domain/usecases/get_funnel_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'funnel_event.dart';
part 'funnel_state.dart';

/// The funnel of a period (BRQ-14 S4): the four counters per day and in
/// total, narrowed by platform, category and event type.
@injectable
class FunnelBloc extends Bloc<FunnelEvent, FunnelState> {
  FunnelBloc(
    this._getFunnelUseCase,
    GetAnalyticsAccessUseCase getAnalyticsAccess, {
    @ignoreParam DateTime Function()? now,
  }) : super(
         FunnelState(
           period: AnalyticsPeriod.lastDays((now ?? DateTime.now)(), 28),
           access: getAnalyticsAccess(),
         ),
       ) {
    on<FunnelStartedEvent>((event, emit) => _load(emit));
    on<FunnelRefreshedEvent>((event, emit) => _load(emit));
    on<FunnelPeriodChangedEvent>(
      (event, emit) => _load(emit, period: event.period),
    );
    on<FunnelFiltersChangedEvent>(
      (event, emit) => _load(emit, filters: event.filters),
    );
  }

  final GetFunnelUseCase _getFunnelUseCase;

  /// Tells the newest request from an older one still in flight.
  int _request = 0;

  Future<void> _load(
    Emitter<FunnelState> emit, {
    AnalyticsPeriod? period,
    FunnelFilters? filters,
  }) async {
    final id = ++_request;
    final previous = state;
    final next = state.copyWith(
      status: const StateStatus.loading(),
      period: period,
      filters: filters,
    );
    emit(next);
    final result = await _getFunnelUseCase(
      GetFunnelParams(period: next.period, filters: next.filters),
    );
    if (id != _request || emit.isDone) return;
    result.fold(
      (failure) => emit(
        // The figures of the same period and filters stay on screen; those
        // of another period or filters would be taken for the new ones.
        next.period == previous.period && next.filters == previous.filters
            ? previous.copyWith(status: StateStatus.error(failure))
            : FunnelState(
                status: StateStatus.error(failure),
                period: next.period,
                filters: next.filters,
                access: previous.access,
              ),
      ),
      (funnel) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          totals: funnel.totals,
          days: funnel.days,
          access: funnel.access,
          loaded: true,
        ),
      ),
    );
  }
}
