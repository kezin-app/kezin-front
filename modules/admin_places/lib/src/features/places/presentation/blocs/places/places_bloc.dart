import 'dart:async';

import 'package:admin_places/src/common/domain/entities/place_enums.dart';
import 'package:admin_places/src/features/places/domain/entities/place.dart';
import 'package:admin_places/src/features/places/domain/usecases/list_places_use_case.dart';
import 'package:admin_places/src/features/places/domain/usecases/watch_place_changes_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'places_event.dart';
part 'places_state.dart';

/// The list of catalog places (BRQ-13 S6 steps 1-2): one page at a time,
/// sorted by name, confirmation date or last change and narrowed by state.
@injectable
class PlacesBloc extends Bloc<PlacesEvent, PlacesState> {
  PlacesBloc(this._listPlacesUseCase, this._watchPlaceChangesUseCase)
    : super(const PlacesState()) {
    _changes = _watchPlaceChangesUseCase
        .connect(const NoParams())
        .listen((_) => add(const PlacesRefreshedEvent()));
    on<PlacesStartedEvent>((event, emit) => _load(emit, state.query));
    on<PlacesRefreshedEvent>(
      (event, emit) => _load(emit, state.query, refreshing: event.requested),
    );
    on<PlacesPageChangedEvent>(
      (event, emit) => _load(emit, state.query.copyWith(page: event.page)),
    );
    on<PlacesSortChangedEvent>(_onSort);
    on<PlacesStateFilterChangedEvent>(
      (event, emit) => _load(
        emit,
        state.query.copyWith(
          page: 1,
          state: event.state,
          clearState: event.state == null,
        ),
      ),
    );
    on<PlacesNotConfirmedFilterChangedEvent>(
      (event, emit) => _load(
        emit,
        state.query.copyWith(page: 1, notChecked90DaysOnly: event.only),
      ),
    );
  }

  final ListPlacesUseCase _listPlacesUseCase;
  final WatchPlaceChangesUseCase _watchPlaceChangesUseCase;
  late final StreamSubscription<Either<Failure, Unit>> _changes;

  @override
  Future<void> close() async {
    await _changes.cancel();
    await _watchPlaceChangesUseCase.disconnect();
    return super.close();
  }

  /// Tells the newest request from an older one still in flight.
  int _request = 0;

  /// The same key flips the direction; another key starts ascending.
  Future<void> _onSort(
    PlacesSortChangedEvent event,
    Emitter<PlacesState> emit,
  ) {
    final query = state.query;
    final flip = query.sortKey == event.key;
    return _load(
      emit,
      query.copyWith(
        page: 1,
        sortKey: event.key,
        ascending: !flip || !query.ascending,
      ),
    );
  }

  Future<void> _load(
    Emitter<PlacesState> emit,
    PlaceListQuery query, {
    bool refreshing = false,
  }) async {
    final id = ++_request;
    final previous = state;
    emit(
      state.copyWith(
        status: const StateStatus.loading(),
        query: query,
        refreshing: refreshing,
      ),
    );
    final result = await _listPlacesUseCase(query);
    if (id != _request || emit.isDone) return;
    result.fold(
      // A failed load keeps the rows and the query of the last good page.
      (failure) => emit(
        previous.copyWith(
          status: StateStatus.error(failure),
          query: query.copyWith(page: previous.query.page),
          refreshing: false,
        ),
      ),
      (loaded) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          items: loaded.items,
          query: query.copyWith(page: loaded.page),
          totalPages: loaded.totalPages,
          totalItems: loaded.totalItems,
          canManage: loaded.canManage,
          refreshing: false,
        ),
      ),
    );
  }
}
