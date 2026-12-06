import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/common/invitations/domain/entities/received_invitation.dart';
import 'package:client_events/src/common/invitations/domain/failures/invitation_failure.dart';
import 'package:client_events/src/features/event_page/domain/usecases/decline_invitation_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_my_participation_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_received_invitation_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/report_invitation_spam_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'received_invitation_bloc.freezed.dart';
part 'received_invitation_event.dart';
part 'received_invitation_state.dart';

/// The invitation a signed-in viewer received for one event (BRQ-07 S4):
/// "Decline" and "Report" next to Join. Maps events to states and calls one
/// use case per event.
@injectable
class ReceivedInvitationBloc
    extends Bloc<ReceivedInvitationEvent, ReceivedInvitationState> {
  ReceivedInvitationBloc(
    @factoryParam this.eventId,
    this._get,
    this._decline,
    this._report,
  ) : super(const ReceivedInvitationState()) {
    on<ReceivedInvitationLoaded>(_onLoaded, transformer: restartable());
    on<ReceivedInvitationDeclinePressed>(_onDecline, transformer: droppable());
    on<ReceivedInvitationReportPressed>(_onReport, transformer: droppable());
  }

  final String eventId;
  final GetReceivedInvitationUseCase _get;
  final DeclineInvitationUseCase _decline;
  final ReportInvitationSpamUseCase _report;

  Future<void> _onLoaded(
    ReceivedInvitationLoaded event,
    Emitter<ReceivedInvitationState> emit,
  ) async {
    final result = await _get(EventIdParams(eventId));
    // A failed read shows no invitation: the page works without it.
    result.fold(
      (_) {},
      (invitation) => emit(state.copyWith(invitation: invitation)),
    );
  }

  Future<void> _onDecline(
    ReceivedInvitationDeclinePressed event,
    Emitter<ReceivedInvitationState> emit,
  ) async {
    final invitation = state.invitation;
    if (invitation == null) return;
    emit(state.copyWith(running: ReceivedInvitationAction.decline));
    final result = await _decline(InvitationIdParams(invitation.invitationId));
    result.fold(
      (failure) => _refused(emit, failure),
      (_) => emit(state.copyWith(invitation: null, running: null)),
    );
  }

  Future<void> _onReport(
    ReceivedInvitationReportPressed event,
    Emitter<ReceivedInvitationState> emit,
  ) async {
    final invitation = state.invitation;
    if (invitation == null) return;
    emit(state.copyWith(running: ReceivedInvitationAction.report));
    final result = await _report(InvitationIdParams(invitation.invitationId));
    result.fold(
      (failure) => _refused(emit, failure),
      (caseNumber) => emit(
        state.copyWith(
          invitation: null,
          running: null,
          caseNumber: caseNumber,
          reportedInvitation: invitation,
          reportSerial: state.reportSerial + 1,
        ),
      ),
    );
  }

  void _refused(Emitter<ReceivedInvitationState> emit, Failure failure) {
    // An invitation that is gone already disappears like a declined one.
    final gone =
        failure is InvitationFailure &&
        failure.reason == InvitationFailureReason.invitationGone;
    emit(
      state.copyWith(
        invitation: gone ? null : state.invitation,
        running: null,
        failure: failure,
        failureSerial: state.failureSerial + 1,
      ),
    );
  }
}
