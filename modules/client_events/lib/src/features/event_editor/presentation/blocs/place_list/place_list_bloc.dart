import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/list_event_categories_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/list_event_places_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'place_list_bloc.freezed.dart';
part 'place_list_event.dart';
part 'place_list_state.dart';

/// The popular places of the picker (BRQ-04 S7.1-S7.2, A21): maps events to
/// states and calls one use case per event. The category of the event is
/// selected from the start. A newer request replaces an older one; a typed
/// query waits for a pause.
@injectable
class PlaceListBloc extends Bloc<PlaceListEvent, PlaceListState> {
  PlaceListBloc(
    @factoryParam this.params,
    this._listPlaces,
    this._listCategories,
  ) : super(PlaceListState(categoryId: params.categoryId)) {
    on<_Started>(_onRequest, transformer: restartable());
    on<_CategoriesRequested>(_onCategories, transformer: restartable());
    on<_LanguageChanged>((event, emit) {
      _generation++;
      add(PlaceListEvent.categoriesRequested(event.languageCode));
      return _load(emit);
    }, transformer: restartable());
    on<_QueryChanged>(_onQueryChanged, transformer: restartable());
    on<_CategorySelected>(_onCategorySelected, transformer: restartable());
  }

  /// The event the places are judged against: its category and time.
  final ListEventPlacesParams params;

  final ListEventPlacesUseCase _listPlaces;
  final ListEventCategoriesUseCase _listCategories;

  static const debounce = Duration(milliseconds: 300);

  /// Counts the language changes: each makes a running load stale.
  int _generation = 0;

  /// Loads the places of the current query and category. An answer to a
  /// query, a category or a language that has changed since is dropped.
  Future<void> _load(Emitter<PlaceListState> emit) async {
    emit(state.copyWith(status: const StateStatus.loading()));
    final query = state.query;
    final categoryId = state.categoryId;
    final generation = _generation;
    final request = ListEventPlacesParams(
      query: query,
      categoryId: categoryId,
      startAt: params.startAt,
      endAt: params.endAt,
    );
    final result = await _listPlaces(request);
    if (generation != _generation ||
        state.query != query ||
        state.categoryId != categoryId) {
      return;
    }
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (places) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          places: places,
          isSearchResult: request.isSearch,
        ),
      ),
    );
  }

  Future<void> _onRequest(_Started event, Emitter<PlaceListState> emit) =>
      _load(emit);

  Future<void> _onCategories(
    _CategoriesRequested event,
    Emitter<PlaceListState> emit,
  ) async {
    final result = await _listCategories(event.languageCode);
    result.fold(
      (_) {},
      (categories) => emit(state.copyWith(categories: categories)),
    );
  }

  Future<void> _onQueryChanged(
    _QueryChanged event,
    Emitter<PlaceListState> emit,
  ) async {
    emit(state.copyWith(query: event.query));
    await Future<void>.delayed(debounce);
    if (emit.isDone) return;
    await _load(emit);
  }

  Future<void> _onCategorySelected(
    _CategorySelected event,
    Emitter<PlaceListState> emit,
  ) {
    emit(state.copyWith(categoryId: event.categoryId));
    return _load(emit);
  }
}
