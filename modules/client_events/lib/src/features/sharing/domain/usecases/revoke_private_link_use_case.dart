import 'package:client_events/src/common/invitations/domain/repositories/invitation_repository.dart';
import 'package:client_events/src/features/sharing/domain/usecases/private_link_params.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Revokes the private link: it stops working at once (BRQ-07 S3 step 4).
@lazySingleton
class RevokePrivateLinkUseCase extends UseCase<Unit, PrivateLinkParams> {
  RevokePrivateLinkUseCase(this._repository);

  final InvitationRepository _repository;

  @override
  FutureEither<Unit> call(PrivateLinkParams params) =>
      _repository.revokePrivateLink(params.eventId);
}
