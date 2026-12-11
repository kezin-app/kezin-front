import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filter_options.dart';
import 'package:client_feed/src/common/filters/domain/usecases/load_feed_filter_options_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'filter_options_bloc.freezed.dart';
part 'filter_options_event.dart';
part 'filter_options_state.dart';

/// The cities and interests the filters offer and name (BRQ-03 S3): the
/// sheet lists them and the chips of the active filters read their names.
/// Maps events to states and calls one use case; a newer request (another
/// language, BRQ-14 AC2) replaces one that still runs.
@injectable
class FilterOptionsBloc extends Bloc<FilterOptionsEvent, FilterOptionsState> {
  FilterOptionsBloc(this._load) : super(const FilterOptionsState()) {
    on<_Started>(_onStarted, transformer: restartable());
  }

  final LoadFeedFilterOptionsUseCase _load;

  Future<void> _onStarted(
    _Started event,
    Emitter<FilterOptionsState> emit,
  ) async {
    emit(
      state.status.isError
          ? state.copyWith(isRetrying: true)
          : state.copyWith(status: const StateStatus.loading()),
    );
    final result = await _load(event.languageCode);
    result.fold(
      (failure) => emit(
        state.copyWith(status: StateStatus.error(failure), isRetrying: false),
      ),
      (options) => emit(
        FilterOptionsState(
          status: const StateStatus.success(),
          options: options,
        ),
      ),
    );
  }
}
