import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_feed/src/common/location/domain/entities/near_you_selection.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_card.dart';
import 'package:client_feed/src/features/feed/domain/usecases/load_feed_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'feed_bloc.freezed.dart';
part 'feed_event.dart';
part 'feed_state.dart';

/// The feed (BRQ-03 S1): maps events to states and calls one use case. Page
/// 1 loads on start, retry and pull to refresh; the next page appends. One
/// request runs at a time: a request that arrives meanwhile is dropped. A
/// change of the "near you" selection (S6) is kept for every later page and
/// loads the first page again. A change of the interface language (BRQ-14
/// AC2) loads it again too and keeps the list until the answer. Signing in or
/// out loads it again. None of these is ever dropped, and a load that started
/// before the change is discarded.
@injectable
class FeedBloc extends Bloc<FeedEvent, FeedState> {
  FeedBloc(this._loadFeed) : super(const FeedState()) {
    // One queue for all events: a request that arrives while another runs
    // is dropped.
    on<FeedEvent>(
      _onEvent,
      transformer: (events, mapper) => droppable<FeedEvent>().call(
        events.where(
          (event) =>
              event is! FeedNearYouChanged &&
              event is! FeedLanguageChanged &&
              event is! FeedViewerChanged,
        ),
        mapper,
      ),
    );
    on<FeedNearYouChanged>(
      (event, emit) => _onNearYouChanged(event.near, emit),
      transformer: restartable(),
    );
    on<FeedLanguageChanged>(
      (event, emit) => _onLanguageChanged(emit),
      transformer: restartable(),
    );
    on<FeedViewerChanged>(
      (event, emit) => _onViewerChanged(emit),
      transformer: restartable(),
    );
  }

  NearYouSelection _near = const NearYouNothing();

  /// Counts the changes that make a running load stale.
  int _generation = 0;

  final LoadFeedUseCase _loadFeed;

  Future<void> _onEvent(FeedEvent event, Emitter<FeedState> emit) =>
      switch (event) {
        FeedStarted() || FeedRetried() => _onFirstPage(emit),
        FeedRefreshed() => _onRefreshed(emit),
        FeedNextPageRequested() => _onNextPage(emit),
        FeedNearYouChanged() ||
        FeedLanguageChanged() ||
        FeedViewerChanged() => Future.value(),
      };

  Future<void> _onNearYouChanged(
    NearYouSelection near,
    Emitter<FeedState> emit,
  ) {
    if (near == _near) return Future.value();
    _near = near;
    _generation++;
    return _onFirstPage(emit);
  }

  Future<void> _onLanguageChanged(Emitter<FeedState> emit) {
    _generation++;
    return state.status.isSuccess ? _onRefreshed(emit) : _onFirstPage(emit);
  }

  Future<void> _onViewerChanged(Emitter<FeedState> emit) {
    _generation++;
    return _onFirstPage(emit);
  }

  Future<void> _onFirstPage(Emitter<FeedState> emit) async {
    emit(
      state.status.isError
          ? state.copyWith(isRetrying: true)
          : const FeedState(status: StateStatus.loading()),
    );
    final generation = _generation;
    final result = await _loadFeed(LoadFeedParams(near: _near));
    // The selection or the language changed meanwhile: its own load answers.
    if (generation != _generation) return;
    result.fold(
      (failure) => emit(FeedState(status: StateStatus.error(failure))),
      (page) => emit(
        FeedState(
          status: const StateStatus.success(),
          events: page.events,
          hasNext: page.hasNext,
          page: page.page,
          fromCache: page.fromCache,
        ),
      ),
    );
  }

  /// Pull to refresh keeps the list on screen until the answer arrives; a
  /// failure keeps it too and says so.
  Future<void> _onRefreshed(Emitter<FeedState> emit) async {
    emit(
      state.copyWith(
        isRefreshing: true,
        isLoadingMore: false,
        refreshFailure: null,
      ),
    );
    final generation = _generation;
    final result = await _loadFeed(LoadFeedParams(near: _near));
    if (generation != _generation) return;
    result.fold(
      (failure) => emit(
        state.events.isEmpty
            ? FeedState(status: StateStatus.error(failure))
            : state.copyWith(isRefreshing: false, refreshFailure: failure),
      ),
      (page) => emit(
        FeedState(
          status: const StateStatus.success(),
          events: page.events,
          hasNext: page.hasNext,
          page: page.page,
          fromCache: page.fromCache,
        ),
      ),
    );
  }

  Future<void> _onNextPage(Emitter<FeedState> emit) async {
    if (!state.hasNext || state.isRefreshing || !state.status.isSuccess) return;
    emit(state.copyWith(isLoadingMore: true, loadMoreFailure: null));
    final generation = _generation;
    final result = await _loadFeed(
      LoadFeedParams(page: state.page + 1, near: _near),
    );
    if (generation != _generation) return;
    result.fold(
      (failure) => emit(
        state.copyWith(isLoadingMore: false, loadMoreFailure: failure),
      ),
      (page) {
        // A page that repeats a card (the feed moved) adds it only once.
        final known = {for (final e in state.events) e.eventId};
        emit(
          state.copyWith(
            events: [
              ...state.events,
              for (final e in page.events)
                if (!known.contains(e.eventId)) e,
            ],
            hasNext: page.hasNext,
            page: page.page,
            isLoadingMore: false,
          ),
        );
      },
    );
  }
}
