/// The groups of the feed, in the order the server sorts them (BRQ-03 S1).
enum FeedTimeGroup {
  today,
  tomorrow,
  thisWeekend,
  later;

  /// An unknown key reads as [later].
  static FeedTimeGroup fromKey(String key) => switch (key) {
    'today' => today,
    'tomorrow' => tomorrow,
    'this_weekend' => thisWeekend,
    _ => later,
  };
}
