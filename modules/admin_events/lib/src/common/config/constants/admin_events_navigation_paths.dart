/// Pages of the events section that only this module opens. The event card
/// that other modules open is in `AdminEventsPaths` of `shared`.
abstract final class AdminEventsNavigationPaths {
  /// The segment below the section's own, in its router.
  static const String listSegment = '';

  /// The absolute path below `/home`.
  static const String list = '/home/events';
}
