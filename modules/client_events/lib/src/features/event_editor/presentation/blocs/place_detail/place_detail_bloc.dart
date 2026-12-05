import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_details.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/get_event_place_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'place_detail_bloc.freezed.dart';
part 'place_detail_event.dart';
part 'place_detail_state.dart';

/// One place with its hours for the event time (BRQ-04 S7.3, A19).
@injectable
class PlaceDetailBloc extends Bloc<PlaceDetailEvent, PlaceDetailState> {
  PlaceDetailBloc(@factoryParam this.params, this._getPlace)
    : super(const PlaceDetailState()) {
    on<PlaceDetailEvent>(_onStarted, transformer: droppable());
  }

  final GetEventPlaceParams params;
  final GetEventPlaceUseCase _getPlace;

  Future<void> _onStarted(
    PlaceDetailEvent event,
    Emitter<PlaceDetailState> emit,
  ) async {
    emit(
      state.status is ErrorStateStatus
          ? state.copyWith(retrying: true)
          : const PlaceDetailState(status: StateStatus.loading()),
    );
    final result = await _getPlace(params);
    result.fold(
      (failure) => emit(PlaceDetailState(status: StateStatus.error(failure))),
      (place) => emit(
        PlaceDetailState(status: const StateStatus.success(), place: place),
      ),
    );
  }
}
