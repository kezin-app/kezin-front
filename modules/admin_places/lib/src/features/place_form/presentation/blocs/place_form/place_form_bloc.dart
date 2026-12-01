import 'package:admin_places/src/features/place_form/domain/entities/place_form_data.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/load_place_form_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'place_form_event.dart';
part 'place_form_state.dart';

/// Opens the place form with its choices and, when a place is edited, the
/// place (BRQ-13 S6 step 1).
@injectable
class PlaceFormBloc extends Bloc<PlaceFormEvent, PlaceFormState> {
  PlaceFormBloc(this._loadPlaceFormUseCase) : super(const PlaceFormState()) {
    on<PlaceFormStartedEvent>(_load);
    on<PlaceFormRetriedEvent>(
      (event, emit) => _load(
        PlaceFormStartedEvent(placeId: state.placeId),
        emit,
      ),
    );
  }

  final LoadPlaceFormUseCase _loadPlaceFormUseCase;

  Future<void> _load(
    PlaceFormStartedEvent event,
    Emitter<PlaceFormState> emit,
  ) async {
    emit(
      PlaceFormState(
        status: const StateStatus.loading(),
        placeId: event.placeId,
      ),
    );
    final result = await _loadPlaceFormUseCase(
      LoadPlaceFormParams(placeId: event.placeId),
    );
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(
        PlaceFormState(
          status: StateStatus.error(failure),
          placeId: event.placeId,
        ),
      ),
      (data) => emit(
        PlaceFormState(
          status: const StateStatus.success(),
          placeId: event.placeId,
          data: data,
        ),
      ),
    );
  }
}
