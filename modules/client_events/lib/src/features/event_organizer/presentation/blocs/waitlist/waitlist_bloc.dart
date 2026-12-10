import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/features/event_organizer/domain/entities/waitlist_entry.dart';
import 'package:client_events/src/features/event_organizer/domain/usecases/load_waitlist_use_case.dart';
import 'package:client_events/src/features/event_organizer/domain/usecases/promote_waitlist_entry_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'waitlist_bloc.freezed.dart';
part 'waitlist_event.dart';
part 'waitlist_state.dart';

/// The waitlist of an own event (BRQ-05 S3): maps events to states and calls
/// one use case per event. After a promotion the list is read again.
@injectable
class WaitlistBloc extends Bloc<WaitlistEvent, WaitlistState> {
  WaitlistBloc(@factoryParam this.eventId, this._load, this._promote)
    : super(const WaitlistState()) {
    on<_Started>(_onStarted, transformer: droppable());
    on<_Promoted>(_onPromoted, transformer: droppable());
  }

  final String eventId;
  final LoadWaitlistUseCase _load;
  final PromoteWaitlistEntryUseCase _promote;

  Future<void> _onStarted(_Started event, Emitter<WaitlistState> emit) async {
    emit(state.copyWith(status: const StateStatus.loading()));
    final result = await _load(eventId);
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (entries) => emit(
        state.copyWith(status: const StateStatus.success(), entries: entries),
      ),
    );
  }

  Future<void> _onPromoted(_Promoted event, Emitter<WaitlistState> emit) async {
    emit(
      state.copyWith(
        promoteStatus: const StateStatus.loading(),
        promotingEntryId: event.entry.entryId,
        promotedName: null,
      ),
    );
    final result = await _promote(
      PromoteWaitlistEntryParams(
        eventId: eventId,
        entryId: event.entry.entryId,
      ),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          promoteStatus: StateStatus.error(failure),
          promotingEntryId: null,
        ),
      ),
      (_) {
        emit(
          state.copyWith(
            promoteStatus: const StateStatus.success(),
            promotingEntryId: null,
            promotedName: event.entry.name,
          ),
        );
        add(const WaitlistEvent.started());
      },
    );
  }
}
