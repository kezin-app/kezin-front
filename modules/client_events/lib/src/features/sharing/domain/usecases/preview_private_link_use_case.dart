import 'package:client_events/src/common/invitations/domain/entities/private_link_preview.dart';
import 'package:client_events/src/common/invitations/domain/repositories/invitation_repository.dart';
import 'package:client_events/src/features/sharing/domain/usecases/private_link_token_params.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The restricted view of a private link, for guests and users (BRQ-07 S5
/// step 1, R6, AC10): title, date, Organizer name and "Private".
@lazySingleton
class PreviewPrivateLinkUseCase
    extends UseCase<PrivateLinkPreview, PrivateLinkTokenParams> {
  PreviewPrivateLinkUseCase(this._repository);

  final InvitationRepository _repository;

  @override
  FutureEither<PrivateLinkPreview> call(PrivateLinkTokenParams params) =>
      _repository.previewPrivateLink(params.token);
}
