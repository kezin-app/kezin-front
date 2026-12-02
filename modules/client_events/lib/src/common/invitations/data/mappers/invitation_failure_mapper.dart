import 'package:client_events/src/common/invitations/domain/failures/invitation_failure.dart';
import 'package:core/core.dart';

/// Maps the backend refusals of the invitations actions to
/// [InvitationFailure] by `details.error_code`. Any other code, and every
/// transport failure, stays as it is.
extension InvitationFailureMapper on Failure {
  Failure toInvitationFailure() {
    final failure = this;
    final details = failure.details;
    if (failure is! BackendFailure || details == null) return failure;
    final reason = switch (details.errorCode) {
      'EVENT_NOT_FOUND' => InvitationFailureReason.eventUnavailable,
      'NOT_EVENT_ORGANIZER' => InvitationFailureReason.notOrganizer,
      'PRIVATE_LINK_PUBLIC_EVENT' ||
      'EVENT_NOT_INVITABLE' => InvitationFailureReason.notInvitable,
      'EVENT_ALREADY_STARTED' => InvitationFailureReason.eventStarted,
      'PRIVATE_LINK_ALREADY_ACTIVE' =>
        InvitationFailureReason.linkAlreadyActive,
      'PRIVATE_LINK_NOT_FOUND' => InvitationFailureReason.linkNotFound,
      'PRIVATE_LINK_INVALID' => InvitationFailureReason.linkInvalid,
      'INVITATION_COOLDOWN_ACTIVE' => InvitationFailureReason.cooldownActive,
      'INVITATION_DAILY_LIMIT_REACHED' =>
        InvitationFailureReason.dailyLimitReached,
      'INVITATION_NOT_FOUND' ||
      'INVITATION_NOT_ACTIVE' => InvitationFailureReason.invitationGone,
      'PRIVATE_LINK_EXPIRY_INVALID' => InvitationFailureReason.expiryInvalid,
      'PRIVATE_LINK_MAX_USES_BELOW_USES' =>
        InvitationFailureReason.maxUsesBelowUses,
      _ => null,
    };
    if (reason == null) return failure;
    return InvitationFailure(
      reason: reason,
      source: failure.source,
      details: details,
    );
  }
}
