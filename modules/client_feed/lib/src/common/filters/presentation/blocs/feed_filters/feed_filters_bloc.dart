import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/domain/usecases/load_feed_filters_use_case.dart';
import 'package:client_feed/src/common/filters/domain/usecases/save_feed_filters_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'feed_filters_bloc.freezed.dart';
part 'feed_filters_event.dart';
part 'feed_filters_state.dart';

/// The filters applied to the feed and the search (BRQ-03 S3): maps events
/// to states; reading the stored filters and applying new ones are one use
/// case each. A save that fails keeps the previous filters.
@injectable
class FeedFiltersBloc extends Bloc<FeedFiltersEvent, FeedFiltersState> {
  FeedFiltersBloc(this._load, this._save) : super(const FeedFiltersState()) {
    on<_Started>(_onStarted, transformer: droppable());
    on<_Applied>(_onApplied, transformer: sequential());
  }

  final LoadFeedFiltersUseCase _load;
  final SaveFeedFiltersUseCase _save;

  Future<void> _onStarted(
    _Started event,
    Emitter<FeedFiltersState> emit,
  ) async {
    final result = await _load(const NoParams());
    emit(state.copyWith(filters: result.getOrElse(() => FeedFilters.empty)));
  }

  Future<void> _onApplied(
    _Applied event,
    Emitter<FeedFiltersState> emit,
  ) async {
    final result = await _save(event.filters);
    result.fold(
      (failure) => emit(
        state.copyWith(
          failure: failure,
          failureSerial: state.failureSerial + 1,
        ),
      ),
      (filters) => emit(
        state.copyWith(
          filters: filters,
          failure: null,
          appliedSerial: state.appliedSerial + 1,
        ),
      ),
    );
  }
}
