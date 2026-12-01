import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/get_event_place_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'place_hours_bloc.freezed.dart';
part 'place_hours_event.dart';
part 'place_hours_state.dart';

/// Whether the chosen catalog place is closed at the event time (BRQ-04
/// A19, AC17): a warning, never a block. A failed check shows nothing.
@injectable
class PlaceHoursBloc extends Bloc<PlaceHoursEvent, PlaceHoursState> {
  PlaceHoursBloc(this._getPlace) : super(const PlaceHoursState()) {
    on<_Checked>(_onChecked, transformer: restartable());
  }

  final GetEventPlaceUseCase _getPlace;

  Future<void> _onChecked(_Checked event, Emitter<PlaceHoursState> emit) async {
    final placeId = event.placeId;
    final start = event.startAt;
    final end = event.endAt;
    if (placeId == null || start == null || end == null) {
      emit(const PlaceHoursState());
      return;
    }
    final result = await _getPlace(
      GetEventPlaceParams(placeId, startAt: start, endAt: end),
    );
    result.fold(
      (_) => emit(const PlaceHoursState()),
      (details) => emit(
        details.summary.isClosedForEvent
            ? PlaceHoursState(closedPlace: details.summary)
            : const PlaceHoursState(),
      ),
    );
  }
}
