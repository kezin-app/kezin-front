import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_attendance/src/common/domain/usecases/tracked_attendance_use_case.dart';
import 'package:client_attendance/src/features/event_qr/domain/entities/event_qr_view.dart';
import 'package:client_attendance/src/features/event_qr/domain/usecases/get_event_qr_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'event_qr_bloc.freezed.dart';
part 'event_qr_event.dart';
part 'event_qr_state.dart';

/// The Organizer's QR screen (BRQ-06 S1 steps 1 and 3): maps events to
/// states and calls one use case. A refresh updates the counter and keeps
/// what is shown when it fails.
@injectable
class EventQrBloc extends Bloc<EventQrEvent, EventQrState> {
  EventQrBloc(@factoryParam this.eventId, this._getEventQr)
    : super(const EventQrState()) {
    on<EventQrStarted>(_onLoad, transformer: droppable());
    on<EventQrRetried>(_onLoad, transformer: droppable());
    on<EventQrRefreshed>(_onRefresh, transformer: droppable());
  }

  /// The event whose code is shown.
  final String eventId;

  final GetEventQrUseCase _getEventQr;

  Future<void> _onLoad(EventQrEvent event, Emitter<EventQrState> emit) async {
    emit(
      state.status is ErrorStateStatus
          ? state.copyWith(retrying: true)
          : const EventQrState(status: StateStatus.loading()),
    );
    final result = await _getEventQr(AttendanceEventParams(eventId));
    result.fold(
      (failure) => emit(EventQrState(status: StateStatus.error(failure))),
      (view) =>
          emit(EventQrState(status: const StateStatus.success(), view: view)),
    );
  }

  Future<void> _onRefresh(
    EventQrRefreshed event,
    Emitter<EventQrState> emit,
  ) async {
    if (state.view == null) return;
    final result = await _getEventQr(AttendanceEventParams(eventId));
    result.fold(
      (_) {},
      (view) =>
          emit(EventQrState(status: const StateStatus.success(), view: view)),
    );
  }
}
