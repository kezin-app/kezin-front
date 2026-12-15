import 'package:client_events/src/common/invitation_reports/data/api/kezin_invitation_spam_report_api.dart';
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

  Future<InvitationCandidatePageResponse> searchCandidates(
    String eventId,
    String query,
  );

  Future<InvitationSendResponse> sendInvitations(
    String eventId,
    List<String> recipientUserIds,
  );

  Future<InvitationQuotaResponse> getQuota();

  Future<InvitationReceivedPageResponse> listReceived(String eventId);

  Future<void> declineInvitation(String invitationId);

  Future<ReportCaseCreatedResponse> reportInvitationSpam(
    String invitationId, {
    required String idempotencyKey,
  });
}

@Singleton(as: InvitationRemoteDataSource)
class InvitationRemoteDataSourceImpl implements InvitationRemoteDataSource {
  InvitationRemoteDataSourceImpl(this._api, this._spamReportApi);

  final KezinInvitationsApi _api;
  final KezinInvitationSpamReportApi _spamReportApi;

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

  @override
  Future<InvitationCandidatePageResponse> searchCandidates(
    String eventId,
    String query,
  ) => _api.invitations.invitationsSearchCandidates(
    eventId: eventId,
    query2: query,
    limit: 30,
  );

  @override
  Future<InvitationSendResponse> sendInvitations(
    String eventId,
    List<String> recipientUserIds,
  ) => _api.invitations.invitationsSendInvitations(
    body: InvitationSendRequest(
      eventId: eventId,
      recipientUserIds: recipientUserIds,
    ),
  );

  @override
  Future<InvitationQuotaResponse> getQuota() =>
      _api.invitations.invitationsGetQuota();

  @override
  Future<InvitationReceivedPageResponse> listReceived(String eventId) =>
      _api.invitations.invitationsListReceived(eventId: eventId, limit: 5);

  @override
  Future<void> declineInvitation(String invitationId) async {
    await _api.invitations.invitationsDeclineInvitation(
      invitationId: invitationId,
    );
  }

  @override
  Future<ReportCaseCreatedResponse> reportInvitationSpam(
    String invitationId, {
    required String idempotencyKey,
  }) async {
    final result = await _spamReportApi.reports
        .reportsCreateInvitationSpamReport(
          idempotencyKey: idempotencyKey,
          body: ReportInvitationSpamRequest(invitationId: invitationId),
        );
    // A new case (201) and the existing one (200) mean the same to the caller.
    return switch (result) {
      ReportsCreateInvitationSpamReport200(:final value) => value,
      ReportsCreateInvitationSpamReport201(:final value) => value,
    };
  }
}
