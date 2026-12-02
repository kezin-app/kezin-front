import 'package:client_events/src/common/invitations/domain/entities/private_link.dart';
import 'package:client_events/src/common/invitations/domain/repositories/invitation_repository.dart';
import 'package:client_events/src/features/sharing/domain/usecases/private_link_params.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Replaces the private link: the old one stops working at once (BRQ-07 S3
/// step 4, AC6).
@lazySingleton
class RegeneratePrivateLinkUseCase
    extends UseCase<PrivateLink, PrivateLinkParams> {
  RegeneratePrivateLinkUseCase(this._repository);

  final InvitationRepository _repository;

  @override
  FutureEither<PrivateLink> call(PrivateLinkParams params) =>
      _repository.regeneratePrivateLink(params.eventId);
}
