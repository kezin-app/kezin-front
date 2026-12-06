import 'package:client_events/src/common/invitations/data/api/kezin_invitations_api.dart'
    as api;
import 'package:client_events/src/common/invitations/domain/entities/invitation_candidate.dart';
import 'package:client_events/src/common/invitations/domain/entities/invitation_quota.dart';
import 'package:client_events/src/common/invitations/domain/entities/private_link.dart';
import 'package:client_events/src/common/invitations/domain/entities/private_link_preview.dart';
import 'package:client_events/src/common/invitations/domain/entities/received_invitation.dart';
import 'package:client_events/src/common/invitations/domain/entities/share_payload.dart';

extension PrivateLinkResponseMapper on api.InvitationPrivateLinkResponse {
  PrivateLink toEntity() => PrivateLink(
    url: url,
    expiresAt: expiresAt,
    maxUses: maxUses,
    usesCount: usesCount,
    validUntil: validUntil,
  );
}

extension SharePayloadResponseMapper on api.InvitationSharePayloadResponse {
  SharePayload toEntity() => SharePayload(
    hasLink: hasLink,
    url: url,
    subject: subject,
    text: text,
    canManageLink: canManageLink,
  );
}

extension PrivateLinkPreviewMapper on api.InvitationPrivateLinkPreviewResponse {
  PrivateLinkPreview toEntity() => switch (this) {
    api.InvitationPrivateLinkActivePreview(
      :final title,
      :final startAt,
      :final organizerDisplayName,
    ) =>
      PrivateLinkPreviewActive(
        title: title,
        startAt: startAt,
        organizerName: organizerDisplayName,
      ),
    api.InvitationPrivateLinkCancelledPreview(:final title) =>
      PrivateLinkPreviewCancelled(title: title),
  };
}

extension PrivateLinkRedeemMapper on api.InvitationPrivateLinkRedeemResponse {
  PrivateLinkRedemption toEntity() => switch (this) {
    api.InvitationPrivateLinkAccepted(:final event, :final alreadyMember) =>
      PrivateLinkAccepted(eventId: event.eventId, alreadyMember: alreadyMember),
    api.InvitationPrivateLinkCancelledPreview(:final title) =>
      PrivateLinkRedemptionCancelled(title: title),
  };
}

extension InvitationCandidateMapper on api.InvitationCandidateItem {
  InvitationCandidate toEntity() => InvitationCandidate(
    userId: person.userId,
    displayName: person.displayName,
    avatarUrl: person.avatar?.url,
    alreadyMember: alreadyMember,
    alreadyInvited: alreadyInvited,
  );
}

extension InvitationQuotaMapper on api.InvitationQuotaResponse {
  InvitationQuota toEntity() => InvitationQuota(
    dailyLimit: dailyLimit,
    remainingToday: remainingToday,
    resetsAt: resetsAt,
    cooldown: switch (cooldown) {
      final c? => InvitationCooldown(
        reason: c.reason,
        until: c.until,
        appealable: c.appealable,
        decisionId: c.decisionId,
      ),
      null => null,
    },
  );
}

extension InvitationSendMapper on api.InvitationSendResponse {
  InvitationSendResult toEntity() =>
      InvitationSendResult(remainingToday: remainingToday, resetsAt: resetsAt);
}

extension ReceivedInvitationMapper on api.InvitationReceivedItem {
  ReceivedInvitation toEntity() => ReceivedInvitation(
    invitationId: invitationId,
    eventId: event.eventId,
    senderId: sender.userId,
    senderName: sender.displayName,
  );
}
