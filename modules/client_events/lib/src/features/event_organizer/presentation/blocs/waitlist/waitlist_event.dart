part of 'waitlist_bloc.dart';

@freezed
sealed class WaitlistEvent with _$WaitlistEvent {
  const factory WaitlistEvent.started() = _Started;

  /// The Organizer chose [entry] to move into a free seat.
  const factory WaitlistEvent.promoted(WaitlistEntry entry) = _Promoted;
}
