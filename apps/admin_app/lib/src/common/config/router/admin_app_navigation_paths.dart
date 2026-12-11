abstract final class AdminAppNavigationPaths {
  static const root = '/';
  static const splashSegment = 'splash';
  static const homeSegment = 'home';

  /// The empty home of the shell (`/home`).
  static const adminHomeSegment = '';

  /// Any other segment under `/home`. It is listed after the sections, so it
  /// matches only an address that belongs to none of them.
  static const notFoundSegment = ':section';

  static const home = '/$homeSegment';
}
