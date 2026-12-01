/// How the feed is ordered (BRQ-03 S2, 4.7 `feed_mode`).
enum FeedMode {
  /// Relevance: interests, district proximity, start time.
  personalized('personalized'),

  /// Start time only, within the city and district (R6).
  nonPersonalized('non_personalized');

  const FeedMode(this.wireValue);

  /// The value of the `mode` parameter and of `feed_mode`.
  final String wireValue;

  /// An unknown or missing value reads as [personalized], the default.
  static FeedMode fromWire(String? value) =>
      value == nonPersonalized.wireValue ? nonPersonalized : personalized;
}
