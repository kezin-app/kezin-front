import 'package:admin_places/src/features/place_form/domain/entities/place_catalog.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/search_place_locations_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'place_location_search_event.dart';
part 'place_location_search_state.dart';

/// The address search of the map point picker (BRQ-13 S6 step 1).
@injectable
class PlaceLocationSearchBloc
    extends Bloc<PlaceLocationSearchEvent, PlaceLocationSearchState> {
  PlaceLocationSearchBloc(this._searchPlaceLocationsUseCase)
    : super(const PlaceLocationSearchState()) {
    on<PlaceLocationSearchSubmittedEvent>(_search);
  }

  final SearchPlaceLocationsUseCase _searchPlaceLocationsUseCase;

  /// Tells the newest search from an older one still in flight.
  int _request = 0;

  Future<void> _search(
    PlaceLocationSearchSubmittedEvent event,
    Emitter<PlaceLocationSearchState> emit,
  ) async {
    final id = ++_request;
    emit(
      PlaceLocationSearchState(
        status: const StateStatus.loading(),
        query: event.query,
      ),
    );
    final result = await _searchPlaceLocationsUseCase(event.query);
    if (id != _request || emit.isDone) return;
    result.fold(
      (failure) => emit(
        PlaceLocationSearchState(
          status: StateStatus.error(failure),
          query: event.query,
        ),
      ),
      (results) => emit(
        PlaceLocationSearchState(
          status: const StateStatus.success(),
          query: event.query,
          results: results,
        ),
      ),
    );
  }
}
