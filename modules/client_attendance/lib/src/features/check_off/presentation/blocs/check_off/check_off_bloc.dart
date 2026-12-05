import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_attendance/src/common/domain/usecases/tracked_attendance_use_case.dart';
import 'package:client_attendance/src/features/check_off/domain/entities/roster_view.dart';
import 'package:client_attendance/src/features/check_off/domain/rules/check_off_change.dart';
import 'package:client_attendance/src/features/check_off/domain/usecases/load_roster_use_case.dart';
import 'package:client_attendance/src/features/check_off/domain/usecases/save_check_off_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'check_off_bloc.freezed.dart';
part 'check_off_event.dart';
part 'check_off_state.dart';

/// «Кто был» of one event (BRQ-06 S2, S3): maps events to states and calls
/// one use case per event. Ticks are kept on the screen until «Готово»; a
/// second «Готово» while one is sent is dropped.
@injectable
class CheckOffBloc extends Bloc<CheckOffEvent, CheckOffState> {
  CheckOffBloc(@factoryParam this.eventId, this._load, this._save)
    : super(const CheckOffState()) {
    on<CheckOffStarted>(_onLoad, transformer: droppable());
    on<CheckOffRetried>(_onLoad, transformer: droppable());
    on<CheckOffToggled>(_onToggled);
    on<CheckOffDone>(_onDone, transformer: droppable());
  }

  /// The event whose attendance is edited.
  final String eventId;

  final LoadRosterUseCase _load;
  final SaveCheckOffUseCase _save;

  Future<void> _onLoad(
    CheckOffEvent event,
    Emitter<CheckOffState> emit,
  ) async {
    emit(
      state.status is ErrorStateStatus
          ? state.copyWith(retrying: true)
          : const CheckOffState(status: StateStatus.loading()),
    );
    final result = await _load(AttendanceEventParams(eventId));
    result.fold(
      (failure) => emit(CheckOffState(status: StateStatus.error(failure))),
      (view) => emit(
        CheckOffState(
          status: const StateStatus.success(),
          view: view,
          ticked: attendedIds(view.items),
        ),
      ),
    );
  }

  void _onToggled(CheckOffToggled event, Emitter<CheckOffState> emit) {
    final view = state.view;
    if (view == null || state.saveStatus.isLoading || view.isReadOnly) return;
    final ticked = {...state.ticked};
    if (event.ticked) {
      ticked.add(event.userId);
    } else {
      ticked.remove(event.userId);
    }
    emit(
      state.copyWith(ticked: ticked, saveStatus: const StateStatus.initial()),
    );
  }

  Future<void> _onDone(CheckOffDone event, Emitter<CheckOffState> emit) async {
    final view = state.view;
    if (view == null || view.isReadOnly) return;
    emit(state.copyWith(saveStatus: const StateStatus.loading()));
    final result = await _save(
      SaveCheckOffParams(eventId: eventId, current: view, ticked: state.ticked),
    );
    result.fold(
      (failure) => emit(state.copyWith(saveStatus: StateStatus.error(failure))),
      (saved) => emit(
        CheckOffState(
          status: const StateStatus.success(),
          view: saved,
          ticked: attendedIds(saved.items),
          saveStatus: const StateStatus.success(),
        ),
      ),
    );
  }
}
