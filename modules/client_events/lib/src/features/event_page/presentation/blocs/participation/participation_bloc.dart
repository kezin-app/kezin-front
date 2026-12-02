import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/features/event_page/domain/entities/join_outcome.dart';
import 'package:client_events/src/features/event_page/domain/entities/my_participation.dart';
import 'package:client_events/src/features/event_page/domain/entities/participation_relation.dart';
import 'package:client_events/src/features/event_page/domain/entities/user_gender.dart';
import 'package:client_events/src/features/event_page/domain/failures/participation_failure.dart';
import 'package:client_events/src/features/event_page/domain/usecases/cancel_join_request_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/confirm_attendance_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_my_participation_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/join_event_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/join_waitlist_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/leave_event_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/leave_waitlist_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'participation_bloc.freezed.dart';
part 'participation_event.dart';
part 'participation_state.dart';

/// The viewer's actions on one event page (BRQ-05 S1-S5): join, request,
/// waitlist, leave, confirm. Maps events to states and calls one use case per
/// event. One action runs at a time: a second tap while one runs is dropped.
/// A success replaces [ParticipationState.mine] with the server's answer and
/// bumps [ParticipationState.changes], so the page reloads its counts.
@injectable
class ParticipationBloc extends Bloc<ParticipationEvent, ParticipationState> {
  ParticipationBloc(
    @factoryParam this.eventId,
    @factoryParam this.gate,
    this._getMine,
    this._join,
    this._joinWaitlist,
    this._cancelRequest,
    this._leaveWaitlist,
    this._leave,
    this._confirm,
  ) : super(const ParticipationState()) {
    on<ParticipationLoaded>(_onLoaded, transformer: droppable());
    on<ParticipationJoinPressed>(_onJoin, transformer: droppable());
    on<ParticipationWaitlistJoinPressed>(
      _onJoinWaitlist,
      transformer: droppable(),
    );
    on<ParticipationGenderChosen>(_onGender, transformer: droppable());
    on<ParticipationRequestCancelled>(
      _onCancelRequest,
      transformer: droppable(),
    );
    on<ParticipationWaitlistLeft>(_onLeaveWaitlist, transformer: droppable());
    on<ParticipationLeft>(_onLeave, transformer: droppable());
    on<ParticipationConfirmed>(_onConfirm, transformer: droppable());
    on<ParticipationNoticeShown>(
      (event, emit) => emit(state.copyWith(failure: null)),
    );
  }

  final String eventId;

  /// The checks before the first join (Story 104.1).
  final BeforeFirstJoinGate gate;

  final GetMyParticipationUseCase _getMine;
  final JoinEventUseCase _join;
  final JoinWaitlistUseCase _joinWaitlist;
  final CancelJoinRequestUseCase _cancelRequest;
  final LeaveWaitlistUseCase _leaveWaitlist;
  final LeaveEventUseCase _leave;
  final ConfirmAttendanceUseCase _confirm;

  Future<void> _onLoaded(
    ParticipationLoaded event,
    Emitter<ParticipationState> emit,
  ) async {
    final result = await _getMine(EventIdParams(eventId));
    // A failed read keeps the page's own state: the server's
    // `join_availability` still drives the button.
    result.fold(
      (_) {},
      (mine) => emit(state.copyWith(mine: mine, loaded: true)),
    );
  }

  Future<void> _onJoin(
    ParticipationJoinPressed event,
    Emitter<ParticipationState> emit,
  ) => _runJoin(
    emit,
    ParticipationAction.join,
    () => _join(
      JoinEventParams(
        eventId: eventId,
        gate: gate,
        categoryId: event.categoryId,
        eventType: event.eventType,
      ),
    ),
    waitlist: false,
    categoryId: event.categoryId,
    eventType: event.eventType,
  );

  Future<void> _onJoinWaitlist(
    ParticipationWaitlistJoinPressed event,
    Emitter<ParticipationState> emit,
  ) => _runJoin(
    emit,
    ParticipationAction.joinWaitlist,
    () => _joinWaitlist(JoinEventParams(eventId: eventId, gate: gate)),
    waitlist: true,
  );

  Future<void> _onGender(
    ParticipationGenderChosen event,
    Emitter<ParticipationState> emit,
  ) {
    final waitlist = state.genderForWaitlist;
    return waitlist
        ? _runJoin(
            emit,
            ParticipationAction.joinWaitlist,
            () => _joinWaitlist(
              JoinEventParams(
                eventId: eventId,
                gate: gate,
                gender: event.gender,
              ),
            ),
            waitlist: true,
          )
        : _runJoin(
            emit,
            ParticipationAction.join,
            () => _join(
              JoinEventParams(
                eventId: eventId,
                gate: gate,
                gender: event.gender,
                categoryId: state.categoryId,
                eventType: state.eventType,
              ),
            ),
            waitlist: false,
            categoryId: state.categoryId,
            eventType: state.eventType,
          );
  }

  Future<void> _runJoin(
    Emitter<ParticipationState> emit,
    ParticipationAction action,
    FutureEither<JoinOutcome> Function() call, {
    required bool waitlist,
    String? categoryId,
    String? eventType,
  }) async {
    emit(
      state.copyWith(
        running: action,
        failure: null,
        categoryId: categoryId,
        eventType: eventType,
      ),
    );
    final result = await call();
    result.fold(
      (failure) {
        if (failure is ParticipationFailure &&
            failure.reason == ParticipationFailureReason.genderNotDeclared) {
          // Ask once, privately, then retry (Q-GENDER).
          emit(
            state.copyWith(
              running: null,
              genderRequests: state.genderRequests + 1,
              genderForWaitlist: waitlist,
            ),
          );
          return;
        }
        emit(_failed(failure, action));
      },
      (outcome) => switch (outcome) {
        JoinSucceeded(:final participation) => emit(
          _succeeded(participation).copyWith(
            // A join less than 24 h before the start asks for the
            // confirmation right away (BRQ-05 A9).
            confirmPrompts:
                !waitlist &&
                    participation.relation == ParticipationRelation.going &&
                    participation.canConfirmAt(DateTime.now())
                ? state.confirmPrompts + 1
                : state.confirmPrompts,
          ),
        ),
        JoinDeclined() => emit(state.copyWith(running: null)),
      },
    );
  }

  Future<void> _onCancelRequest(
    ParticipationRequestCancelled event,
    Emitter<ParticipationState> emit,
  ) => _runAction(
    emit,
    ParticipationAction.cancelRequest,
    () => _cancelRequest(EventIdParams(eventId)),
  );

  Future<void> _onLeaveWaitlist(
    ParticipationWaitlistLeft event,
    Emitter<ParticipationState> emit,
  ) => _runAction(
    emit,
    ParticipationAction.leaveWaitlist,
    () => _leaveWaitlist(EventIdParams(eventId)),
  );

  Future<void> _onLeave(
    ParticipationLeft event,
    Emitter<ParticipationState> emit,
  ) => _runAction(
    emit,
    ParticipationAction.leave,
    () => _leave(EventIdParams(eventId)),
  );

  Future<void> _onConfirm(
    ParticipationConfirmed event,
    Emitter<ParticipationState> emit,
  ) => _runAction(
    emit,
    ParticipationAction.confirm,
    () => _confirm(EventIdParams(eventId)),
  );

  Future<void> _runAction(
    Emitter<ParticipationState> emit,
    ParticipationAction action,
    FutureEither<MyParticipation> Function() call,
  ) async {
    emit(state.copyWith(running: action, failure: null));
    final result = await call();
    result.fold(
      (failure) => emit(_failed(failure, action)),
      (mine) => emit(_succeeded(mine)),
    );
  }

  ParticipationState _succeeded(MyParticipation mine) => state.copyWith(
    mine: mine,
    loaded: true,
    running: null,
    failure: null,
    changes: state.changes + 1,
  );

  ParticipationState _failed(Failure failure, ParticipationAction action) {
    final stateMoved =
        failure is ParticipationFailure &&
        (failure.reason == ParticipationFailureReason.stateChanged ||
            failure.reason == ParticipationFailureReason.eventFull);
    return state.copyWith(
      running: null,
      failure: failure,
      failureSerial: state.failureSerial + 1,
      failedAction: action,
      // The state moved on (a full event, a request already decided): the
      // page reloads and shows the new one.
      changes: stateMoved ? state.changes + 1 : state.changes,
    );
  }
}
