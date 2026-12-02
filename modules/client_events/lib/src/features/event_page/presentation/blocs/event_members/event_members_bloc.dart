import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_member.dart';
import 'package:client_events/src/features/event_page/domain/usecases/list_event_members_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'event_members_bloc.freezed.dart';
part 'event_members_event.dart';
part 'event_members_state.dart';

/// The members of an event for the Organizer and joined participants (BRQ-05
/// S6): maps events to states and calls one use case. A second request while
/// one runs is dropped.
@injectable
class EventMembersBloc extends Bloc<EventMembersEvent, EventMembersState> {
  EventMembersBloc(@factoryParam this.eventId, this._list)
    : super(const EventMembersState()) {
    on<EventMembersStarted>(_onLoad, transformer: droppable());
    on<EventMembersMoreRequested>(_onLoad, transformer: droppable());
  }

  final String eventId;
  final ListEventMembersUseCase _list;

  Future<void> _onLoad(
    EventMembersEvent event,
    Emitter<EventMembersState> emit,
  ) async {
    final more = event is EventMembersMoreRequested;
    if (more && !state.hasNext) return;
    final page = more ? state.page + 1 : 1;
    emit(
      state.copyWith(
        status: const StateStatus.loading(),
        members: more ? state.members : const [],
      ),
    );
    final result = await _list(ListEventMembersParams(eventId, page: page));
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (loaded) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          members: more
              ? [...state.members, ...loaded.members]
              : loaded.members,
          hasNext: loaded.hasNext,
          page: page,
        ),
      ),
    );
  }
}
