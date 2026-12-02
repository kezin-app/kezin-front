import 'package:client_events/src/common/invitations/domain/entities/private_link.dart';
import 'package:client_events/src/common/invitations/domain/failures/invitation_failure.dart';
import 'package:client_events/src/common/invitations/domain/repositories/invitation_repository.dart';
import 'package:client_events/src/features/sharing/domain/usecases/private_link_params.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Reads the active private link (BRQ-07 S3 step 1). "No link yet" is an
/// answer, not a failure: it succeeds with null.
@lazySingleton
class GetPrivateLinkUseCase extends UseCase<PrivateLink?, PrivateLinkParams> {
  GetPrivateLinkUseCase(this._repository);

  final InvitationRepository _repository;

  @override
  FutureEither<PrivateLink?> call(PrivateLinkParams params) async {
    final result = await _repository.getPrivateLink(params.eventId);
    return result.fold(
      (failure) =>
          failure is InvitationFailure &&
              failure.reason == InvitationFailureReason.linkNotFound
          ? const Right(null)
          : Left(failure),
      Right.new,
    );
  }
}
