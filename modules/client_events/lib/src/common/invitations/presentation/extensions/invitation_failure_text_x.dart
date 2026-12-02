import 'package:client_events/src/common/invitations/domain/failures/invitation_failure.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

/// The text of a failed invitations action.
extension InvitationFailureTextX on Failure {
  String invitationMessage(BuildContext context) {
    final l10n = context.l10n;
    final failure = this;
    if (failure is InvitationFailure) {
      return switch (failure.reason) {
        InvitationFailureReason.expiryInvalid => l10n.privateLinkErrorExpiry,
        InvitationFailureReason.maxUsesBelowUses =>
          l10n.privateLinkErrorMaxUses,
        InvitationFailureReason.eventStarted ||
        InvitationFailureReason.notInvitable => l10n.privateLinkErrorStarted,
        InvitationFailureReason.cooldownActive => l10n.inviteErrorCooldown,
        InvitationFailureReason.dailyLimitReached => l10n.inviteErrorLimit,
        InvitationFailureReason.invitationGone => l10n.invitationGone,
        InvitationFailureReason.linkInvalid ||
        InvitationFailureReason.eventUnavailable ||
        InvitationFailureReason.notOrganizer ||
        InvitationFailureReason.linkNotFound ||
        InvitationFailureReason.linkAlreadyActive =>
          l10n.privateLinkErrorGeneric,
      };
    }
    return switch (failure) {
      NoConnectionFailure() || TimeoutFailure() => l10n.privateLinkErrorOffline,
      _ => l10n.privateLinkErrorGeneric,
    };
  }
}
