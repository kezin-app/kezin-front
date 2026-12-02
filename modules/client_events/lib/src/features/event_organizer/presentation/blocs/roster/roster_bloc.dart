import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/features/event_organizer/domain/entities/release_result.dart';
import 'package:client_events/src/features/event_organizer/domain/entities/roster_entry.dart';
import 'package:client_events/src/features/event_organizer/domain/usecases/load_roster_use_case.dart';
import 'package:client_events/src/features/event_organizer/domain/usecases/release_unconfirmed_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'roster_bloc.freezed.dart';
part 'roster_event.dart';
part 'roster_state.dart';

/// Who is going and who confirmed (BRQ-05 S4): maps events to states and
/// calls one use case per event. After a release the roster is read again.
@injectable
class RosterBloc extends Bloc<RosterEvent, RosterState> {
  RosterBloc(
    @factoryParam this.eventId,
    @factoryParam this.startAt,
    this._load,
    this._release,
  ) : super(const RosterState()) {
    on<_Started>(_onStarted, transformer: droppable());
    on<_ReleaseRequested>(_onRelease, transformer: droppable());
  }

  final String eventId;

  /// The event start, which opens the release at start − 2 h.
  final DateTime? startAt;

  final LoadRosterUseCase _load;
  final ReleaseUnconfirmedUseCase _release;

  Future<void> _onStarted(_Started event, Emitter<RosterState> emit) async {
    emit(state.copyWith(status: const StateStatus.loading()));
    final result = await _load(eventId);
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (entries) => emit(
        state.copyWith(status: const StateStatus.success(), entries: entries),
      ),
    );
  }

  Future<void> _onRelease(
    _ReleaseRequested event,
    Emitter<RosterState> emit,
  ) async {
    emit(
      state.copyWith(
        releaseStatus: const StateStatus.loading(),
        released: null,
      ),
    );
    final result = await _release(
      ReleaseUnconfirmedParams(eventId: eventId, startAt: startAt),
    );
    result.fold(
      (failure) =>
          emit(state.copyWith(releaseStatus: StateStatus.error(failure))),
      (done) {
        emit(
          state.copyWith(
            releaseStatus: const StateStatus.success(),
            released: done,
          ),
        );
        add(const RosterEvent.started());
      },
    );
  }
}
