import 'package:client_events/src/common/invitations/domain/repositories/invitation_repository.dart';
import 'package:client_events/src/features/event_page/domain/usecases/decline_invitation_use_case.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

/// Reports an invitation as spam in one tap (BRQ-07 S4 step 4, R10, AC12):
/// a case of category R11 is filed without the ReportForm and its case number
/// is returned. One `Idempotency-Key` per user action, so a repeat returns the
/// same case.
@lazySingleton
class ReportInvitationSpamUseCase extends UseCase<String, InvitationIdParams> {
  ReportInvitationSpamUseCase(this._repository);

  final InvitationRepository _repository;

  @override
  FutureEither<String> call(InvitationIdParams params) =>
      _repository.reportInvitationSpam(
        params.invitationId,
        idempotencyKey: const Uuid().v4(),
      );
}
