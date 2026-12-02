import 'package:client_events/src/common/invitations/domain/repositories/invitation_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class InvitationIdParams extends Equatable {
  const InvitationIdParams(this.invitationId);

  final String invitationId;

  @override
  List<Object?> get props => [invitationId];
}

/// Declines an invitation; it disappears and the sender gets no notice
/// (BRQ-07 S4 step 3, R9, AC13).
@lazySingleton
class DeclineInvitationUseCase extends UseCase<Unit, InvitationIdParams> {
  DeclineInvitationUseCase(this._repository);

  final InvitationRepository _repository;

  @override
  FutureEither<Unit> call(InvitationIdParams params) =>
      _repository.declineInvitation(params.invitationId);
}
