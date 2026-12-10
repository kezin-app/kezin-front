import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/features/event_organizer/domain/entities/join_request.dart';
import 'package:client_events/src/features/event_organizer/domain/entities/join_request_decision.dart';
import 'package:client_events/src/features/event_organizer/domain/failures/join_request_not_pending_failure.dart';
import 'package:client_events/src/features/event_organizer/domain/usecases/decide_join_request_use_case.dart';
import 'package:client_events/src/features/event_organizer/domain/usecases/list_join_requests_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'join_requests_bloc.freezed.dart';
part 'join_requests_event.dart';
part 'join_requests_state.dart';

/// The organizer's list of join requests (BRQ-05 S2): maps events to states
/// and calls one use case per event. A decided row leaves the list; a request
/// that was decided meanwhile reloads it.
@injectable
class JoinRequestsBloc extends Bloc<JoinRequestsEvent, JoinRequestsState> {
  JoinRequestsBloc(@factoryParam this.eventId, this._list, this._decide)
    : super(const JoinRequestsState()) {
    on<_Started>(_onStarted, transformer: droppable());
    on<_Decided>(_onDecided, transformer: concurrent());
  }

  final String eventId;
  final ListJoinRequestsUseCase _list;
  final DecideJoinRequestUseCase _decide;

  Future<void> _onStarted(
    _Started event,
    Emitter<JoinRequestsState> emit,
  ) async {
    emit(state.copyWith(status: const StateStatus.loading()));
    final result = await _list(eventId);
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (requests) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          requests: requests,
          deciding: const {},
        ),
      ),
    );
  }

  Future<void> _onDecided(
    _Decided event,
    Emitter<JoinRequestsState> emit,
  ) async {
    final id = event.request.participationId;
    emit(
      state.copyWith(
        deciding: {...state.deciding, id: event.approve},
        notice: null,
        failure: null,
      ),
    );
    final result = await _decide(
      DecideJoinRequestParams(
        eventId: eventId,
        participationId: id,
        approve: event.approve,
      ),
    );
    final rest = {...state.deciding}..remove(id);
    result.fold(
      (failure) {
        emit(state.copyWith(deciding: rest, failure: failure));
        // Decided meanwhile or no longer open: the list is read again.
        if (failure is JoinRequestNotPendingFailure) {
          add(const JoinRequestsEvent.started());
        }
      },
      (decision) => emit(
        state.copyWith(
          deciding: rest,
          failure: null,
          requests: [
            for (final request in state.requests)
              if (request.participationId != id) request,
          ],
          notice: JoinRequestNotice(request: event.request, decision: decision),
        ),
      ),
    );
  }
}
