import 'package:admin_places/src/features/place_form/domain/entities/place_details.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/confirm_place_information_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'place_confirm_event.dart';
part 'place_confirm_state.dart';

/// "Information is still correct": moves the confirmation date to today
/// (BRQ-13 S6 step 2).
@injectable
class PlaceConfirmBloc extends Bloc<PlaceConfirmEvent, PlaceConfirmState> {
  PlaceConfirmBloc(this._confirmPlaceInformationUseCase)
    : super(const PlaceConfirmState()) {
    on<PlaceConfirmSubmittedEvent>(_confirm);
    on<PlaceConfirmResetEvent>(
      (event, emit) => emit(const PlaceConfirmState()),
    );
  }

  final ConfirmPlaceInformationUseCase _confirmPlaceInformationUseCase;

  Future<void> _confirm(
    PlaceConfirmSubmittedEvent event,
    Emitter<PlaceConfirmState> emit,
  ) async {
    if (state.status.isLoading) return;
    emit(const PlaceConfirmState(status: StateStatus.loading()));
    final result = await _confirmPlaceInformationUseCase(event.revision);
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(PlaceConfirmState(status: StateStatus.error(failure))),
      (confirmed) => emit(
        PlaceConfirmState(
          status: const StateStatus.success(),
          confirmed: confirmed,
        ),
      ),
    );
  }
}
