import 'package:client_events/src/common/invitations/domain/entities/private_link_preview.dart';
import 'package:client_events/src/common/invitations/domain/repositories/invitation_repository.dart';
import 'package:client_events/src/features/sharing/domain/usecases/private_link_token_params.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Opens a private link as a signed-in user (BRQ-07 S5 step 2, R3): the
/// server grants the right to join; the join itself, and with it the counted
/// use, happens on the event page after a one-tap confirmation (AC11, D-3).
@lazySingleton
class RedeemPrivateLinkUseCase
    extends UseCase<PrivateLinkRedemption, PrivateLinkTokenParams> {
  RedeemPrivateLinkUseCase(this._repository);

  final InvitationRepository _repository;

  @override
  FutureEither<PrivateLinkRedemption> call(PrivateLinkTokenParams params) =>
      _repository.redeemPrivateLink(params.token);
}
