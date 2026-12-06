/// Pages of the metrics section that only this module opens. The user
/// counter that other modules open is in `AdminAnalyticsPaths` of `shared`.
abstract final class AdminAnalyticsNavigationPaths {
  /// The segments below the section's own, in its router.
  static const String metricsSegment = '';
  static const String funnelSegment = 'funnel';

  /// The absolute paths below `/home`.
  static const String metrics = '/home/metrics';
  static const String funnel = '/home/metrics/$funnelSegment';
}
