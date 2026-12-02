import 'package:client_events/src/common/invitations/data/api/kezin_invitations_api.dart'
    as api;
import 'package:client_events/src/common/invitations/domain/entities/private_link.dart';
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
