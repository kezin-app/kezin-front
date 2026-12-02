/// The viewer's relation to an event (contract `ParticipationRelation`, BRQ-05
/// 4.6), read from a plain string so an unknown value never fails the page.
enum ParticipationRelation {
  none,
  pending,
  waitlisted,
  going,
  organizer;

  static ParticipationRelation fromKey(String key) => switch (key) {
    'pending' => pending,
    'waitlisted' => waitlisted,
    'going' => going,
    'organizer' => organizer,
    _ => none,
  };
}

/// How Join behaves for the viewer: at once, or as a request (an Approval
/// event, or an Open event under the reliability restriction, BRQ-05 A3).
enum ParticipationJoinMode {
  instant,
  request;

  static ParticipationJoinMode fromKey(String key) =>
      key == 'request' ? request : instant;
}

/// The Attendance Confirmation state (BRQ-05 4.6): `reset` means the
/// Organizer changed date, time or place and the participant confirms again
/// (A8).
enum ConfirmationStatus {
  none,
  confirmed,
  reset;

  static ConfirmationStatus fromKey(String key) => switch (key) {
    'confirmed' => confirmed,
    'reset' => reset,
    _ => none,
  };
}
