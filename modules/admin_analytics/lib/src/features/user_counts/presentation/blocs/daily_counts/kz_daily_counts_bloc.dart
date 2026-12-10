import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/features/user_counts/domain/entities/kz_user_count_summary.dart';
import 'package:admin_analytics/src/features/user_counts/domain/usecases/list_kz_user_counts_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'kz_daily_counts_event.dart';
part 'kz_daily_counts_state.dart';

/// The daily counts of users from Kazakhstan of a period, newest day first,
/// one page at a time (BRQ-13 S4 step 1).
@injectable
class KzDailyCountsBloc extends Bloc<KzDailyCountsEvent, KzDailyCountsState> {
  KzDailyCountsBloc(
    this._listCountsUseCase, {
    @ignoreParam DateTime Function()? now,
  }) : super(
         KzDailyCountsState(
           period: AnalyticsPeriod.lastDays((now ?? DateTime.now)(), 31),
         ),
       ) {
    on<KzDailyCountsStartedEvent>((event, emit) => _load(emit, page: 1));
    on<KzDailyCountsRefreshedEvent>(
      // The Refresh button of the screen shows the progress; the rows on
      // screen stay without a second progress line over the table.
      (event, emit) => _load(
        emit,
        page: state.page,
        quiet: state.items.isNotEmpty && state.failure == null,
      ),
    );
    on<KzDailyCountsPeriodChangedEvent>(
      (event, emit) => _load(emit, period: event.period, page: 1),
    );
    on<KzDailyCountsPageChangedEvent>(
      (event, emit) => _load(emit, page: event.page),
    );
  }

  final ListKzUserCountsUseCase _listCountsUseCase;

  /// Tells the newest request from an older one still in flight.
  int _request = 0;

  Future<void> _load(
    Emitter<KzDailyCountsState> emit, {
    required int page,
    AnalyticsPeriod? period,
    bool quiet = false,
  }) async {
    final id = ++_request;
    final previous = state;
    final next = state.copyWith(
      status: quiet ? state.status : const StateStatus.loading(),
      period: period,
      page: page,
    );
    emit(next);
    final result = await _listCountsUseCase(
      ListKzUserCountsParams(period: next.period, page: page),
    );
    if (id != _request || emit.isDone) return;
    result.fold(
      (failure) => emit(
        previous.copyWith(
          status: StateStatus.error(failure),
          period: next.period,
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
