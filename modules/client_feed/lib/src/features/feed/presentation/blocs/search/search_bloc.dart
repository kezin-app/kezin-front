import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_card.dart';
import 'package:client_feed/src/features/feed/domain/usecases/clear_recent_searches_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/load_recent_searches_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/remember_search_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/remove_recent_search_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/search_events_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'search_bloc.freezed.dart';
part 'search_event.dart';
part 'search_state.dart';

/// The search of the feed (BRQ-03 S4): maps events to states; each event
/// calls one use case. A query of 2 or more characters is searched after a
/// 300 ms pause (a newer query replaces the pending one); a shorter one
/// shows the recent queries. One request for the next page runs at a time.
@injectable
class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(
    this._search,
    this._loadRecents,
    this._removeRecent,
    this._clearRecents,
    this._remember,
  ) : super(const SearchState()) {
    on<_Started>(_onStarted, transformer: droppable());
    on<_QueryChanged>(_onQueryChanged, transformer: restartable());
    on<_NextPageRequested>(_onNextPage, transformer: droppable());
    on<_RecentRemoved>(_onRecentRemoved, transformer: sequential());
    on<_RecentsCleared>(_onRecentsCleared, transformer: sequential());
    on<_ResultOpened>(_onResultOpened, transformer: sequential());
  }

  /// The pause before a typed query is searched (BRQ-03 S4 step 2).
  static const defaultPause = Duration(milliseconds: 300);

  final SearchEventsUseCase _search;
  final LoadRecentSearchesUseCase _loadRecents;
  final RemoveRecentSearchUseCase _removeRecent;
  final ClearRecentSearchesUseCase _clearRecents;
  final RememberSearchUseCase _remember;

  Future<void> _onStarted(_Started event, Emitter<SearchState> emit) async {
    final result = await _loadRecents(const NoParams());
    emit(state.copyWith(recents: result.getOrElse(() => const [])));
  }

  Future<void> _onQueryChanged(
    _QueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    final text = event.text.trim();
    if (text.length < SearchEventsUseCase.minLength) {
      emit(
        SearchState(query: event.text, recents: state.recents),
      );
      final recents = await _loadRecents(const NoParams());
      if (emit.isDone) return;
      emit(state.copyWith(recents: recents.getOrElse(() => const [])));
      return;
    }
    // Retry of the same query after an error keeps the error on screen.
    final retrying =
        event.submitted && state.status.isError && state.query.trim() == text;
    emit(
      retrying
          ? state.copyWith(isRetrying: true)
          : SearchState(
              query: event.text,
              status: const StateStatus.loading(),
              recents: state.recents,
            ),
    );
    if (!event.submitted) {
      await Future<void>.delayed(defaultPause);
      // A newer query replaced this one during the pause.
      if (emit.isDone) return;
    }
    final result = await _search(
      SearchEventsParams(text: text, remember: event.submitted),
    );
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(
        state.copyWith(status: StateStatus.error(failure), isRetrying: false),
      ),
      (page) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          isRetrying: false,
          events: page.events,
          page: page.page,
          hasNext: page.hasNext,
        ),
      ),
    );
  }

  Future<void> _onNextPage(
    _NextPageRequested event,
    Emitter<SearchState> emit,
  ) async {
    if (!state.hasNext || state.isLoadingMore || !state.status.isSuccess) {
      return;
    }
    final text = state.query.trim();
    emit(state.copyWith(isLoadingMore: true, loadMoreFailure: null));
    final result = await _search(
      SearchEventsParams(text: text, page: state.page + 1),
    );
    // The query changed while the page loaded: its answer is not wanted.
    if (state.query.trim() != text) return;
    result.fold(
      (failure) =>
          emit(state.copyWith(isLoadingMore: false, loadMoreFailure: failure)),
      (page) {
        final known = {for (final e in state.events) e.eventId};
        emit(
          state.copyWith(
            events: [
              ...state.events,
              for (final e in page.events)
                if (!known.contains(e.eventId)) e,
            ],
            page: page.page,
            hasNext: page.hasNext,
            isLoadingMore: false,
          ),
        );
      },
    );
  }

  Future<void> _onRecentRemoved(
    _RecentRemoved event,
    Emitter<SearchState> emit,
  ) async {
    final result = await _removeRecent(event.query);
    emit(state.copyWith(recents: result.getOrElse(() => const [])));
  }

  Future<void> _onRecentsCleared(
    _RecentsCleared event,
    Emitter<SearchState> emit,
  ) async {
    final result = await _clearRecents(const NoParams());
    emit(state.copyWith(recents: result.getOrElse(() => const [])));
  }

  Future<void> _onResultOpened(
    _ResultOpened event,
    Emitter<SearchState> emit,
  ) async {
    await _remember(event.query);
  }
}
