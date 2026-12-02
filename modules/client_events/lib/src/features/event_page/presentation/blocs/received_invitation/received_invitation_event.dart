part of 'received_invitation_bloc.dart';

@freezed
sealed class ReceivedInvitationEvent with _$ReceivedInvitationEvent {
  /// A signed-in viewer's page loaded: reads the invitation for this event.
  const factory ReceivedInvitationEvent.loaded() = ReceivedInvitationLoaded;

  const factory ReceivedInvitationEvent.declinePressed() =
      ReceivedInvitationDeclinePressed;

  const factory ReceivedInvitationEvent.reportPressed() =
      ReceivedInvitationReportPressed;
}
