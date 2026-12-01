import 'package:admin_analytics/src/common/domain/entities/analytics_access.dart';
import 'package:admin_analytics/src/features/user_counts/domain/entities/kz_user_count_summary.dart';
import 'package:admin_analytics/src/features/user_counts/domain/usecases/get_kz_user_count_summary_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'kz_user_count_summary_event.dart';
part 'kz_user_count_summary_state.dart';

/// The regulator dashboard of users from Kazakhstan (BRQ-13 S4 step 2).
@injectable
class KzUserCountSummaryBloc
    extends Bloc<KzUserCountSummaryEvent, KzUserCountSummaryState> {
  KzUserCountSummaryBloc(this._getSummaryUseCase)
    : super(const KzUserCountSummaryState()) {
    on<KzUserCountSummaryStartedEvent>((event, emit) => _load(emit));
    on<KzUserCountSummaryRefreshedEvent>((event, emit) => _load(emit));
  }

  final GetKzUserCountSummaryUseCase _getSummaryUseCase;

  Future<void> _load(Emitter<KzUserCountSummaryState> emit) async {
    final previous = state;
    emit(previous.copyWith(status: const StateStatus.loading()));
    final result = await _getSummaryUseCase(const NoParams());
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(previous.copyWith(status: StateStatus.error(failure))),
      (overview) => emit(
        KzUserCountSummaryState(
          status: const StateStatus.success(),
          summary: overview.summary,
          access: overview.access,
        ),
      ),
    );
  }
}
