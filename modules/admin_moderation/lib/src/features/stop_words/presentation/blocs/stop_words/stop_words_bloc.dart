import 'package:admin_moderation/src/features/stop_words/domain/entities/stop_word.dart';
import 'package:admin_moderation/src/features/stop_words/domain/usecases/list_stop_words_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'stop_words_event.dart';
part 'stop_words_state.dart';

/// The stop-word list (BRQ-04 S5 step 1, R11): one page at a time, narrowed
/// by language and severity and sorted by term or date.
@injectable
class StopWordsBloc extends Bloc<StopWordsEvent, StopWordsState> {
  StopWordsBloc(
    this._listStopWordsUseCase, {
    @ignoreParam DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const StopWordsState()) {
    on<StopWordsStartedEvent>((event, emit) => _load(emit, state, page: 1));
    on<StopWordsRefreshedEvent>(
      (event, emit) => _load(emit, state, page: state.page),
    );
    on<StopWordsPageChangedEvent>(
      (event, emit) => _load(emit, state, page: event.page),
    );
    on<StopWordsFilterChangedEvent>(
      (event, emit) => _load(
        emit,
        state.copyWith(
          language: event.language,
          clearLanguage: event.language == null,
          severity: event.severity,
          clearSeverity: event.severity == null,
        ),
        page: 1,
      ),
    );
    on<StopWordsSortChangedEvent>((event, emit) {
      // Choosing the sorted column again reverses it; a new column starts
      // with its natural order: A to Z for terms, newest first for dates.
      final same = event.key == state.sortKey;
      final ascending = same
          ? !state.ascending
          : event.key == StopWordSortKey.term;
      return _load(
        emit,
        state.copyWith(sortKey: event.key, ascending: ascending),
        page: 1,
      );
    });
  }

  final ListStopWordsUseCase _listStopWordsUseCase;
  final DateTime Function() _now;

  /// Tells the newest request from an older one still in flight.
  int _request = 0;

  Future<void> _load(
    Emitter<StopWordsState> emit,
    StopWordsState next, {
    required int page,
  }) async {
    final id = ++_request;
    final previous = state;
    emit(next.copyWith(status: const StateStatus.loading(), page: page));
    final result = await _listStopWordsUseCase(
      ListStopWordsParams(
        page: page,
        sortKey: next.sortKey,
        ascending: next.ascending,
        language: next.language,
        severity: next.severity,
      ),
    );
    if (id != _request || emit.isDone) return;
    result.fold(
      (failure) => emit(
        previous.copyWith(
          status: StateStatus.error(failure),
          language: next.language,
          clearLanguage: next.language == null,
          severity: next.severity,
          clearSeverity: next.severity == null,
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
          canEdit: loaded.canEdit,
          loadedAt: _now(),
        ),
      ),
    );
  }
}
