import 'package:client_events/src/common/invitations/domain/entities/received_invitation.dart';
import 'package:client_events/src/common/invitations/domain/repositories/invitation_repository.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_my_participation_use_case.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The invitation the caller received for an event, the oldest first (BRQ-07
/// S4 step 2); null when there is none. Declined, reported and accepted
/// invitations are not listed by the server (R9, R10).
@lazySingleton
class GetReceivedInvitationUseCase
    extends UseCase<ReceivedInvitation?, EventIdParams> {
  GetReceivedInvitationUseCase(this._repository);

  final InvitationRepository _repository;

  @override
  FutureEither<ReceivedInvitation?> call(EventIdParams params) async {
    final result = await _repository.listReceived(params.eventId);
    return result.map((items) => items.isEmpty ? null : items.first);
  }
}
