/// What a decision on a join request led to (BRQ-05 S2, A5).
enum JoinRequestOutcome {
  /// Approved with a free seat: the person is going.
  going,

  /// Approved but the event is full: the person is at the top of the
  /// waitlist (A5).
  waitlisted,

  /// Declined.
  declined,
}
