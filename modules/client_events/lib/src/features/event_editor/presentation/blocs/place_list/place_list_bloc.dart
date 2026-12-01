import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/list_event_places_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'place_list_bloc.freezed.dart';
part 'place_list_event.dart';
part 'place_list_state.dart';

/// The popular places of the picker (BRQ-04 S7.1-S7.2, A21): maps events to
/// states and calls one use case. A newer request replaces an older one; a
/// typed query waits for a pause.
@injectable
class PlaceListBloc extends Bloc<PlaceListEvent, PlaceListState> {
  PlaceListBloc(
    @factoryParam this.params,
    this._listPlaces,
  ) : super(PlaceListState(categoryId: params.categoryId)) {
    on<_Started>(_onRequest, transformer: restartable());
    on<_QueryChanged>(_onQueryChanged, transformer: restartable());
    on<_CategoryFilterToggled>(_onToggled, transformer: restartable());
  }

  /// The event the places are judged against: its category and time.
  final ListEventPlacesParams params;

  final ListEventPlacesUseCase _listPlaces;

  static const debounce = Duration(milliseconds: 300);

  Future<void> _load(
    Emitter<PlaceListState> emit, {
    required String query,
    required bool filterByCategory,
  }) async {
    emit(
      state.copyWith(
        status: const StateStatus.loading(),
        query: query,
        filterByCategory: filterByCategory,
      ),
    );
    final result = await _listPlaces(
      ListEventPlacesParams(
        query: query,
        categoryId: filterByCategory ? params.categoryId : null,
        startAt: params.startAt,
        endAt: params.endAt,
      ),
    );
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (places) => emit(
        state.copyWith(status: const StateStatus.success(), places: places),
      ),
    );
  }

  Future<void> _onRequest(_Started event, Emitter<PlaceListState> emit) =>
      _load(emit, query: state.query, filterByCategory: state.filterByCategory);

  Future<void> _onQueryChanged(
    _QueryChanged event,
    Emitter<PlaceListState> emit,
  ) async {
    emit(state.copyWith(query: event.query));
    await Future<void>.delayed(debounce);
    if (emit.isDone) return;
    await _load(
      emit,
      query: event.query,
      filterByCategory: state.filterByCategory,
    );
  }

  Future<void> _onToggled(
    _CategoryFilterToggled event,
    Emitter<PlaceListState> emit,
  ) => _load(
    emit,
    query: state.query,
    filterByCategory: !state.filterByCategory,
  );
}
