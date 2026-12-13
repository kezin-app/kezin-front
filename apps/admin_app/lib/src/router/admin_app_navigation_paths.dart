abstract final class AdminAppNavigationPaths {
  static const root = '/';
  static const splashSegment = 'splash';
  static const homeSegment = 'home';

  /// The empty home of the shell (`/home`).
  static const adminHomeSegment = '';

  /// Any other address under `/home`, however deep. It is listed after the
  /// sections, so it matches only an address that no screen of theirs has.
  static const notFoundSegment = '*';

  /// An address the shell does not know either: where any address that no
  /// route has is read as.
  static const unknownAddress = '/$homeSegment/page-not-found';

  static const home = '/$homeSegment';

  /// Where browser Back leads while nobody is signed in.
  static const signIn = '/sign-in';
}
