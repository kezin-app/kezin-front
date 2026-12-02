import 'package:client_events/src/common/invitations/domain/entities/private_link.dart';
import 'package:client_events/src/common/invitations/domain/repositories/invitation_repository.dart';
import 'package:client_events/src/features/sharing/domain/usecases/private_link_params.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Creates the private link with the given limits (BRQ-07 S3 step 2).
@lazySingleton
class CreatePrivateLinkUseCase extends UseCase<PrivateLink, PrivateLinkParams> {
  CreatePrivateLinkUseCase(this._repository);

  final InvitationRepository _repository;

  @override
  FutureEither<PrivateLink> call(PrivateLinkParams params) =>
      _repository.createPrivateLink(params.eventId, params.limits);
}
