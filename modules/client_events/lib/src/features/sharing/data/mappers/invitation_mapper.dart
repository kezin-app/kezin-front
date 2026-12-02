import 'package:client_events/src/common/invitations/data/api/kezin_invitations_api.dart'
    as api;
import 'package:client_events/src/features/sharing/domain/entities/private_link.dart';

extension PrivateLinkResponseMapper on api.InvitationPrivateLinkResponse {
  PrivateLink toEntity() => PrivateLink(
    url: url,
    expiresAt: expiresAt,
    maxUses: maxUses,
    usesCount: usesCount,
    validUntil: validUntil,
  );
}
