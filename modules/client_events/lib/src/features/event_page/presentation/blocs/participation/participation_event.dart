part of 'participation_bloc.dart';

@freezed
sealed class ParticipationEvent with _$ParticipationEvent {
  /// The page loaded for a signed-in viewer: read their own participation.
  const factory ParticipationEvent.loaded() = ParticipationLoaded;

  /// "Join" was tapped; [categoryId] and [eventType] are the anonymous
  /// analytics parameters of the event.
  const factory ParticipationEvent.joinPressed({
    String? categoryId,
    String? eventType,
  }) = ParticipationJoinPressed;

  /// "Join waitlist" was tapped.
  const factory ParticipationEvent.waitlistJoinPressed() =
      ParticipationWaitlistJoinPressed;

  /// The private gender asked for by the server was chosen; the last join or
  /// waitlist join is retried.
  const factory ParticipationEvent.genderChosen(UserGender gender) =
      ParticipationGenderChosen;

  /// "Cancel request" was confirmed.
  const factory ParticipationEvent.requestCancelled() =
      ParticipationRequestCancelled;

  /// "Leave waitlist" was tapped.
  const factory ParticipationEvent.waitlistLeft() = ParticipationWaitlistLeft;

  /// "Leave" was confirmed in the Dialog.
  const factory ParticipationEvent.left() = ParticipationLeft;

  /// "I'm coming" was tapped.
  const factory ParticipationEvent.confirmed() = ParticipationConfirmed;

  /// The failure was shown; it is cleared.
  const factory ParticipationEvent.noticeShown() = ParticipationNoticeShown;
}
