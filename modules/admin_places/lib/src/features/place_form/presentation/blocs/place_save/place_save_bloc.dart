import 'package:admin_places/src/features/place_form/domain/entities/place_details.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_form_issue.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/place_form_invalid_failure.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/save_place_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'place_save_event.dart';
part 'place_save_state.dart';

/// Saves the place form (BRQ-13 S6 steps 1-2).
@injectable
class PlaceSaveBloc extends Bloc<PlaceSaveEvent, PlaceSaveState> {
  PlaceSaveBloc(this._savePlaceUseCase) : super(const PlaceSaveState()) {
    on<PlaceSaveSubmittedEvent>(_save);
    on<PlaceSaveResetEvent>((event, emit) => emit(const PlaceSaveState()));
  }

  final SavePlaceUseCase _savePlaceUseCase;

  Future<void> _save(
    PlaceSaveSubmittedEvent event,
    Emitter<PlaceSaveState> emit,
  ) async {
    // One request at a time: a second tap while one runs is ignored.
    if (state.status.isLoading) return;
    emit(const PlaceSaveState(status: StateStatus.loading()));
    final result = await _savePlaceUseCase(event.params);
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(
        PlaceSaveState(
          status: StateStatus.error(failure),
          issues: failure is PlaceFormInvalidFailure
              ? failure.issues
              : const [],
        ),
      ),
      (saved) => emit(
        PlaceSaveState(status: const StateStatus.success(), saved: saved),
      ),
    );
  }
}
