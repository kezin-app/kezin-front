import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/common/invitations/domain/entities/private_link_preview.dart';
import 'package:client_events/src/common/invitations/domain/failures/invitation_failure.dart';
import 'package:client_events/src/features/sharing/domain/usecases/preview_private_link_use_case.dart';
import 'package:client_events/src/features/sharing/domain/usecases/private_link_token_params.dart';
import 'package:client_events/src/features/sharing/domain/usecases/redeem_private_link_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'private_invite_bloc.freezed.dart';
part 'private_invite_event.dart';
part 'private_invite_state.dart';

/// The restricted view of a private link and its "Join" (BRQ-07 S5). Maps
/// events to states and calls one use case per event.
@injectable
class PrivateInviteBloc extends Bloc<PrivateInviteEvent, PrivateInviteState> {
  PrivateInviteBloc(
    @factoryParam this.token,
    this._preview,
    this._redeem,
  ) : super(const PrivateInviteState()) {
    on<PrivateInviteStarted>(_onStarted, transformer: restartable());
    on<PrivateInviteJoinPressed>(_onJoin, transformer: droppable());
  }

  final String token;
  final PreviewPrivateLinkUseCase _preview;
  final RedeemPrivateLinkUseCase _redeem;

  Future<void> _onStarted(
    PrivateInviteStarted event,
    Emitter<PrivateInviteState> emit,
  ) async {
    // A retry keeps the previous failure on screen, with Retry loading.
    emit(state.copyWith(loading: true));
    final result = await _preview(PrivateLinkTokenParams(token));
    result.fold(
      (failure) => emit(
        _isInvalid(failure)
            ? state.copyWith(loading: false, invalid: true, loadFailure: null)
            : state.copyWith(loading: false, loadFailure: failure),
      ),
      (preview) => emit(
        state.copyWith(loading: false, preview: preview, loadFailure: null),
      ),
    );
  }

  Future<void> _onJoin(
    PrivateInviteJoinPressed event,
    Emitter<PrivateInviteState> emit,
  ) async {
    emit(state.copyWith(joining: true));
    final result = await _redeem(PrivateLinkTokenParams(token));
    result.fold(
      (failure) => emit(
        _isInvalid(failure)
            ? state.copyWith(joining: false, invalid: true)
            : state.copyWith(
                joining: false,
                joinFailure: failure,
                joinFailureSerial: state.joinFailureSerial + 1,
              ),
      ),
      (redemption) => emit(switch (redemption) {
        PrivateLinkAccepted(:final eventId) => state.copyWith(
          joining: false,
          openEventId: eventId,
        ),
        PrivateLinkRedemptionCancelled() => state.copyWith(
          joining: false,
          cancelledOnJoin: true,
        ),
      }),
    );
  }

  /// A revoked, expired or used-up link, or an Organizer who blocked the
  /// caller, all read as "Invitation no longer valid" (A3; BRQ-05 A4).
  static bool _isInvalid(Failure failure) =>
      failure is InvitationFailure &&
      (failure.reason == InvitationFailureReason.linkInvalid ||
          failure.reason == InvitationFailureReason.eventUnavailable);
}
