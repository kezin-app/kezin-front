import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_feed/src/common/popular_places/domain/entities/popular_place.dart';
import 'package:client_feed/src/common/popular_places/domain/usecases/load_popular_places_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'popular_places_bloc.freezed.dart';
part 'popular_places_event.dart';
part 'popular_places_state.dart';

/// The popular places of a city without events (BRQ-03 A12): maps events to
/// states and calls one use case; a request that arrives while one runs is
/// dropped.
@injectable
class PopularPlacesBloc extends Bloc<PopularPlacesEvent, PopularPlacesState> {
  PopularPlacesBloc(this._load) : super(const PopularPlacesState()) {
    on<_Started>(_onStarted, transformer: droppable());
  }

  final LoadPopularPlacesUseCase _load;

  Future<void> _onStarted(
    _Started event,
    Emitter<PopularPlacesState> emit,
  ) async {
    emit(const PopularPlacesState(status: StateStatus.loading()));
    final result = await _load(const NoParams());
    result.fold(
      (failure) => emit(PopularPlacesState(status: StateStatus.error(failure))),
      (places) => emit(
        PopularPlacesState(
          status: const StateStatus.success(),
          places: places,
        ),
      ),
    );
  }
}
