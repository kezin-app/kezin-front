/// What a signed-in viewer is on a card (BRQ-03 S1.4): going, requested or
/// on the waitlist. Guests, and unknown values, have none.
enum FeedViewerStatus {
  none,
  going,
  pending,
  waitlisted;

  static FeedViewerStatus fromKey(String? key, {int? waitlistPosition}) =>
      switch (key) {
        'going' => going,
        'pending' => pending,
        _ when waitlistPosition != null => waitlisted,
        _ => none,
      };
}
