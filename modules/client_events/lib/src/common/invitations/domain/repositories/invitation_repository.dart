import 'package:client_events/src/common/invitations/domain/entities/invitation_candidate.dart';
import 'package:client_events/src/common/invitations/domain/entities/invitation_quota.dart';
import 'package:client_events/src/common/invitations/domain/entities/private_link.dart';
import 'package:client_events/src/common/invitations/domain/entities/private_link_preview.dart';
import 'package:client_events/src/common/invitations/domain/entities/received_invitation.dart';
import 'package:client_events/src/common/invitations/domain/entities/share_payload.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The invitations module (`invitations_*`) as the client uses it.
abstract interface class InvitationRepository {
  /// The active link; a failure with `linkNotFound` when there is none.
  FutureEither<PrivateLink> getPrivateLink(String eventId);

  FutureEither<PrivateLink> createPrivateLink(
    String eventId,
    PrivateLinkLimits limits,
  );

  FutureEither<PrivateLink> updatePrivateLink(
    String eventId,
    PrivateLinkLimits limits,
  );

  /// Replaces the active link at once; the old one stops working.
  FutureEither<PrivateLink> regeneratePrivateLink(String eventId);

  FutureEither<Unit> revokePrivateLink(String eventId);

  /// The share text and link in the interface language.
  FutureEither<SharePayload> getSharePayload(String eventId);

  /// The restricted view of a private link (guests too); a refusal with
  /// `linkInvalid` when the link no longer works.
  FutureEither<PrivateLinkPreview> previewPrivateLink(String token);

  /// Opens the link as a signed-in user: grants the right to join. A use is
  /// counted only when the person then joins (D-3).
  FutureEither<PrivateLinkRedemption> redeemPrivateLink(String token);

  /// People whose display name matches [query] (display name only).
  FutureEither<List<InvitationCandidate>> searchCandidates(
    String eventId,
    String query,
  );

  /// Sends the invitations; the answer is the quota that remains.
  FutureEither<InvitationSendResult> sendInvitations(
    String eventId,
    List<String> recipientUserIds,
  );

  FutureEither<InvitationQuota> getQuota();

  /// The caller's active invitations to [eventId].
  FutureEither<List<ReceivedInvitation>> listReceived(String eventId);

  /// Silent: the sender gets no notice (R9).
  FutureEither<Unit> declineInvitation(String invitationId);

  /// One-tap spam report of category R11 without the ReportForm; returns the
  /// case number (BRQ-07 S4 step 4, R10, AC12). [idempotencyKey] is one per
  /// user action.
  FutureEither<String> reportInvitationSpam(
    String invitationId, {
    required String idempotencyKey,
  });
}
