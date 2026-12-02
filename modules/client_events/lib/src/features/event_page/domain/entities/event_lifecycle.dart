/// The lifecycle states a visitor can see on an event page (the contract's
/// `state`, read as a plain string so an unknown value never fails the page).
enum EventLifecycle {
  published,
  completed,
  cancelled,

  /// Waiting for the moderator (BRQ-04 S4, AC9).
  underReview,

  /// Returned to the organizer's draft with a reason (BRQ-04 S4.2).
  draft,

  /// Hidden pending review after an edit matched a stop word (BRQ-04 A16).
  hidden,

  /// Any other value; shown like a published event without a label.
  other;

  static EventLifecycle fromKey(String key) => switch (key) {
    'published' => published,
    'completed' => completed,
    'cancelled' => cancelled,
    'under_review' => underReview,
    'draft' => draft,
    'hidden' => hidden,
    _ => other,
  };
}
