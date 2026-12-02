import 'package:client_events/src/common/invitations/domain/entities/invitation_quota.dart';
import 'package:client_events/src/common/invitations/domain/repositories/invitation_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The caller's daily invitation quota and own cooldown (BRQ-07 R5, A5, A6).
@lazySingleton
class GetInvitationQuotaUseCase extends UseCase<InvitationQuota, NoParams> {
  GetInvitationQuotaUseCase(this._repository);

  final InvitationRepository _repository;

  @override
  FutureEither<InvitationQuota> call(NoParams params) => _repository.getQuota();
}
