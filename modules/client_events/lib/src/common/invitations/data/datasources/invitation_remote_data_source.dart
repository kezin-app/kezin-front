import 'package:client_events/src/common/invitations/data/api/kezin_invitations_api.dart';
import 'package:injectable/injectable.dart';

/// The `invitations_*` operations of the generated `/v1` client.
abstract interface class InvitationRemoteDataSource {
  Future<InvitationPrivateLinkResponse> getPrivateLink(String eventId);

  Future<InvitationPrivateLinkResponse> createPrivateLink(
    String eventId,
    InvitationPrivateLinkCreateRequest body,
  );

  Future<InvitationPrivateLinkResponse> updatePrivateLink(
    String eventId,
    InvitationPrivateLinkUpdateRequest body,
  );

  Future<InvitationPrivateLinkResponse> regeneratePrivateLink(String eventId);

  Future<void> revokePrivateLink(String eventId);

  Future<InvitationSharePayloadResponse> getSharePayload(String eventId);

  Future<InvitationPrivateLinkPreviewResponse> previewPrivateLink(String token);

  Future<InvitationPrivateLinkRedeemResponse> redeemPrivateLink(String token);
}

@Singleton(as: InvitationRemoteDataSource)
class InvitationRemoteDataSourceImpl implements InvitationRemoteDataSource {
  InvitationRemoteDataSourceImpl(this._api);

  final KezinInvitationsApi _api;

  @override
  Future<InvitationPrivateLinkResponse> getPrivateLink(String eventId) =>
      _api.invitations.invitationsGetPrivateLink(eventId: eventId);

  @override
  Future<InvitationPrivateLinkResponse> createPrivateLink(
    String eventId,
    InvitationPrivateLinkCreateRequest body,
  ) => _api.invitations.invitationsCreatePrivateLink(
    eventId: eventId,
    body: body,
  );

  @override
  Future<InvitationPrivateLinkResponse> updatePrivateLink(
    String eventId,
    InvitationPrivateLinkUpdateRequest body,
  ) => _api.invitations.invitationsUpdatePrivateLink(
    eventId: eventId,
    body: body,
  );

  @override
  Future<InvitationPrivateLinkResponse> regeneratePrivateLink(
    String eventId,
  ) => _api.invitations.invitationsRegeneratePrivateLink(eventId: eventId);

  @override
  Future<void> revokePrivateLink(String eventId) async {
    await _api.invitations.invitationsRevokePrivateLink(eventId: eventId);
  }

  @override
  Future<InvitationSharePayloadResponse> getSharePayload(String eventId) =>
      _api.invitations.invitationsGetSharePayload(eventId: eventId);

  @override
  Future<InvitationPrivateLinkPreviewResponse> previewPrivateLink(
    String token,
  ) => _api.invitations.invitationsPreviewPrivateLink(
    body: InvitationPrivateLinkPreviewRequest(token: token),
  );

  @override
  Future<InvitationPrivateLinkRedeemResponse> redeemPrivateLink(String token) =>
      _api.invitations.invitationsRedeemPrivateLink(
        body: InvitationPrivateLinkRedeemRequest(token: token),
      );
}
