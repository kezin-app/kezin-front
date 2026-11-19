/// Layer 2. Sizes in dp from the Figma "Size Usage" rules and from the
/// base components on pages 00–03 of the Kezin file.
abstract final class KezinSize {
  /// Minimum touch target on mobile.
  static const double touchTargetMobile = 48;

  /// Minimum pointer target on web.
  static const double touchTargetWeb = 24;

  /// Inside cards, rows and toolbars.
  static const double buttonSmall = 40;

  /// Main action of a screen.
  static const double buttonMedium = 48;

  /// Showcase only.
  static const double buttonLarge = 64;

  static const double listItem56 = 56;
  static const double listItem72 = 72;
  static const double listItem88 = 88;

  static const double avatar32 = 32;
  static const double avatar40 = 40;
  static const double avatar56 = 56;
  static const double avatar80 = 80;

  /// The only icon size in Figma (`Shared/Icon/*`, 24×24 grid).
  static const double icon = 24;

  static const double referenceWidthMobile = 440;
  static const double referenceWidthDesktop = 1440;

  /// `Shared/TextField/*/Medium` control height.
  static const double textFieldMedium = 56;

  /// `Shared/Chip/*` height.
  static const double chip = 32;

  /// `Mobile/AppBar/Compact` height.
  static const double appBarCompact = 52;

  /// `Mobile/Snackbar`, `Desktop/Snackbar` single-line height.
  static const double snackbar = 48;

  /// `Shared/NavigationItem` vertical indicator.
  static const double navigationIndicatorWidth = 56;
  static const double navigationIndicatorHeight = 32;

  /// `Desktop/NavigationRail` width.
  static const double navigationRail = 80;

  /// `Mobile/BottomSheet` drag handle.
  static const double dragHandleWidth = 32;
  static const double dragHandleHeight = 4;

  /// `Shared/Progress` linear track height.
  static const double progressLinear = 8;

  /// `Desktop/Table` header and data row heights.
  static const double tableHeaderRow = 56;
  static const double tableRow = 64;

  /// Default outline of controls, cards and dividers.
  static const double strokeDefault = 1;

  /// Checkbox, radio and switch outline; focused and error field border.
  static const double strokeEmphasized = 2;
}
