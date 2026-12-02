part of 'received_invitation_bloc.dart';

enum ReceivedInvitationAction { decline, report }

@freezed
sealed class ReceivedInvitationState with _$ReceivedInvitationState {
  const factory ReceivedInvitationState({
    /// The invitation to this event; null when there is none (or it is gone).
    ReceivedInvitation? invitation,

    /// The action in flight; its button shows the loading state.
    ReceivedInvitationAction? running,
    Failure? failure,
    @Default(0) int failureSerial,

    /// The case number of the last spam report, shown once; changes with each
    /// report through [reportSerial].
    String? caseNumber,
    @Default(0) int reportSerial,
  }) = _ReceivedInvitationState;
}
