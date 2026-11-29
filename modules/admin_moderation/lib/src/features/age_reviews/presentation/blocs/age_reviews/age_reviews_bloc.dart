import 'package:admin_moderation/src/features/age_reviews/domain/entities/age_review.dart';
import 'package:admin_moderation/src/features/age_reviews/domain/usecases/list_age_reviews_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'age_reviews_event.dart';
part 'age_reviews_state.dart';

/// The list of age reviews (BRQ-01 A14, AC10): one page at a time, narrowed
/// by status.
@injectable
class AgeReviewsBloc extends Bloc<AgeReviewsEvent, AgeReviewsState> {
  AgeReviewsBloc(
    this._listAgeReviewsUseCase, {
    @ignoreParam DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const AgeReviewsState()) {
    on<AgeReviewsStartedEvent>((event, emit) => _load(emit, 1, state.filter));
    on<AgeReviewsRefreshedEvent>(
      (event, emit) => _load(emit, state.page, state.filter),
    );
    on<AgeReviewsPageChangedEvent>(
      (event, emit) => _load(emit, event.page, state.filter),
    );
    on<AgeReviewsFilterChangedEvent>(
      (event, emit) => _load(emit, 1, event.status),
    );
  }

  final ListAgeReviewsUseCase _listAgeReviewsUseCase;
  final DateTime Function() _now;

  /// Tells the newest request from an older one still in flight.
  int _request = 0;

  Future<void> _load(
    Emitter<AgeReviewsState> emit,
    int page,
    AgeReviewStatus? filter,
  ) async {
    final id = ++_request;
    final previous = state;
    emit(
      state.copyWith(
        status: const StateStatus.loading(),
        page: page,
        filter: filter,
        clearFilter: filter == null,
      ),
    );
    final result = await _listAgeReviewsUseCase(
      ListAgeReviewsParams(page: page, status: filter),
    );
    if (id != _request || emit.isDone) return;
    result.fold(
      (failure) => emit(
        previous.copyWith(
          status: StateStatus.error(failure),
          filter: filter,
          clearFilter: filter == null,
        ),
      ),
      (loaded) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          items: loaded.items,
          page: loaded.page,
          totalPages: loaded.totalPages,
          totalItems: loaded.totalItems,
          canDecide: loaded.canDecide,
          loadedAt: _now(),
        ),
      ),
    );
  }
}
