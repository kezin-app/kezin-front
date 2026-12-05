import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/common/invitations/domain/entities/private_link.dart';
import 'package:client_events/src/common/invitations/domain/failures/invitation_failure.dart';
import 'package:client_events/src/features/sharing/domain/usecases/create_private_link_use_case.dart';
import 'package:client_events/src/features/sharing/domain/usecases/get_private_link_use_case.dart';
import 'package:client_events/src/features/sharing/domain/usecases/private_link_params.dart';
import 'package:client_events/src/features/sharing/domain/usecases/regenerate_private_link_use_case.dart';
import 'package:client_events/src/features/sharing/domain/usecases/revoke_private_link_use_case.dart';
import 'package:client_events/src/features/sharing/domain/usecases/update_private_link_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'private_link_bloc.freezed.dart';
part 'private_link_event.dart';
part 'private_link_state.dart';

/// The «Ссылка-приглашение» screen of one Private Event (BRQ-07 S3): reads,
/// creates, limits, regenerates and revokes the link. Maps events to states
/// and calls one use case per event; one action runs at a time.
@injectable
class PrivateLinkBloc extends Bloc<PrivateLinkEvent, PrivateLinkState> {
  PrivateLinkBloc(
    @factoryParam this.eventId,
    this._get,
    this._create,
    this._update,
    this._regenerate,
    this._revoke,
  ) : super(const PrivateLinkState()) {
    on<PrivateLinkStarted>(_onStarted, transformer: restartable());
    on<PrivateLinkCreatePressed>(_onCreate, transformer: droppable());
    on<PrivateLinkLimitsSaved>(_onSaveLimits, transformer: droppable());
    on<PrivateLinkRegenerated>(_onRegenerate, transformer: droppable());
    on<PrivateLinkRevoked>(_onRevoke, transformer: droppable());
  }

  final String eventId;
  final GetPrivateLinkUseCase _get;
  final CreatePrivateLinkUseCase _create;
  final UpdatePrivateLinkUseCase _update;
  final RegeneratePrivateLinkUseCase _regenerate;
  final RevokePrivateLinkUseCase _revoke;

  Future<void> _onStarted(
    PrivateLinkStarted event,
    Emitter<PrivateLinkState> emit,
  ) async {
    // A retry keeps the previous failure on screen, with Retry loading.
    emit(state.copyWith(loading: true));
    final result = await _get(PrivateLinkParams(eventId));
    result.fold(
      (failure) => emit(state.copyWith(loading: false, loadFailure: failure)),
      (link) =>
          emit(state.copyWith(loading: false, link: link, loadFailure: null)),
    );
  }

  Future<void> _onCreate(
    PrivateLinkCreatePressed event,
    Emitter<PrivateLinkState> emit,
  ) => _run(
    emit,
    PrivateLinkAction.create,
    () => _create(PrivateLinkParams(eventId)),
  );

  Future<void> _onSaveLimits(
    PrivateLinkLimitsSaved event,
    Emitter<PrivateLinkState> emit,
  ) => _run(
    emit,
    PrivateLinkAction.saveLimits,
    () => _update(PrivateLinkParams(eventId, event.limits)),
  );

  Future<void> _onRegenerate(
    PrivateLinkRegenerated event,
    Emitter<PrivateLinkState> emit,
  ) => _run(
    emit,
    PrivateLinkAction.regenerate,
    () => _regenerate(PrivateLinkParams(eventId)),
  );

  Future<void> _onRevoke(
    PrivateLinkRevoked event,
    Emitter<PrivateLinkState> emit,
  ) async {
    emit(state.copyWith(running: PrivateLinkAction.revoke));
    final result = await _revoke(PrivateLinkParams(eventId));
    result.fold(
      (failure) => _refused(emit, failure),
      (_) => emit(
        PrivateLinkState(
          loading: false,
          doneSerial: state.doneSerial + 1,
          done: PrivateLinkAction.revoke,
          failureSerial: state.failureSerial,
        ),
      ),
    );
  }

  Future<void> _run(
    Emitter<PrivateLinkState> emit,
    PrivateLinkAction action,
    Future<Either<Failure, PrivateLink>> Function() call,
  ) async {
    emit(state.copyWith(running: action));
    final result = await call();
    result.fold(
      (failure) => _refused(emit, failure),
      (link) => emit(
        state.copyWith(
          link: link,
          running: null,
          doneSerial: state.doneSerial + 1,
          done: action,
        ),
      ),
    );
  }

  void _refused(Emitter<PrivateLinkState> emit, Failure failure) {
    // The link was created on another device: show it.
    final reload =
        failure is InvitationFailure &&
        failure.reason == InvitationFailureReason.linkAlreadyActive;
    emit(
      state.copyWith(
        running: null,
        failure: failure,
        failureSerial: state.failureSerial + 1,
      ),
    );
    if (reload) add(const PrivateLinkEvent.started());
  }
}
