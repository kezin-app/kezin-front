/// The reasons an Organizer gives for cancelling (BRQ-04 S3.1, contract
/// `EventCancelReason`); `other` needs text.
enum CancelReason {
  weatherOrForceMajeure('weather_or_force_majeure'),
  notEnoughParticipants('not_enough_participants'),
  organizerCannotAttend('organizer_cannot_attend'),
  venueUnavailable('venue_unavailable'),
  other('other');

  const CancelReason(this.wire);

  final String wire;
}
