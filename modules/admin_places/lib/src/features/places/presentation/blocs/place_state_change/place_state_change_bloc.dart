import 'package:admin_places/src/features/places/domain/entities/place.dart';
import 'package:admin_places/src/features/places/domain/usecases/change_place_state_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'place_state_change_event.dart';
part 'place_state_change_state.dart';

@injectable
class PlaceStateChangeBloc
    extends Bloc<PlaceStateChangeEvent, PlaceStateChangeState> {
  PlaceStateChangeBloc(this._changePlaceStateUseCase)
    : super(const PlaceStateChangeState()) {
    on<PlaceStateChangeSubmittedEvent>(_change);
    on<PlaceStateChangeResetEvent>(
      (event, emit) => emit(const PlaceStateChangeState()),
    );
  }

  final ChangePlaceStateUseCase _changePlaceStateUseCase;

  Future<void> _change(
    PlaceStateChangeSubmittedEvent event,
    Emitter<PlaceStateChangeState> emit,
  ) async {
    // One request at a time: a second tap while one runs is ignored.
    if (state.status.isLoading) return;
    emit(const PlaceStateChangeState(status: StateStatus.loading()));
    final result = await _changePlaceStateUseCase(event.change);
    if (emit.isDone) return;
    result.fold(
      (failure) =>
          emit(PlaceStateChangeState(status: StateStatus.error(failure))),
      (_) => emit(const PlaceStateChangeState(status: StateStatus.success())),
    );
  }
}
