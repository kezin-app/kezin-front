/// Pages of the preferences module that the Profile tab opens (BRQ-02 S1).
///
/// Relative paths: they open only inside the Profile tab, through the router
/// of the tab (`context.router.pushPath`), never as root paths.
abstract final class ClientPreferencesPaths {
  static const String settings = 'settings';
  static const String appearance = 'appearance';
  static const String locale = 'locale';
}
