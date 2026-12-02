import 'package:client_events/src/common/invitations/domain/entities/invitation_quota.dart';
import 'package:client_events/src/common/invitations/domain/repositories/invitation_repository.dart';
import 'package:client_events/src/features/sharing/domain/usecases/send_invitations_params.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Sends in-app invitations (BRQ-07 S4 step 1, R5, A5-A7). The server decides
/// the limit, the cooldown and a recipient who blocked the sender; the answer
/// never carries per-recipient outcomes, so the sender is told nothing about
/// a block (A7).
@lazySingleton
class SendInvitationsUseCase
    extends UseCase<InvitationSendResult, SendInvitationsParams> {
  SendInvitationsUseCase(this._repository);

  final InvitationRepository _repository;

  @override
  FutureEither<InvitationSendResult> call(SendInvitationsParams params) =>
      _repository.sendInvitations(params.eventId, params.recipientUserIds);
}
