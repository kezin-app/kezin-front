import 'package:client_events/src/common/invitation_reports/data/api/kezin_invitation_spam_report_api.dart';
import 'package:client_events/src/common/invitations/data/api/kezin_invitations_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated invitations client on the API client that sends the bearer
/// token when there is one (the private-link preview also answers guests).
@module
abstract class InvitationApiModule {
  @lazySingleton
  KezinInvitationsApi invitationsApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(KezinInvitationsApi.new);

  @lazySingleton
  KezinInvitationSpamReportApi invitationSpamReportApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(KezinInvitationSpamReportApi.new);
}
