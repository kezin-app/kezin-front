/// The colour role a paint of `Product/Shared/AuthHero` is bound to in
/// Figma.
enum KezinAuthHeroRole {
  brand,
  tertiaryContainer,
  onSurface,
  surface,
  onPrimary,
}

/// The colours of the Figma SVG export of `Product/Shared/AuthHero`
/// (`61509:1649`, read 2026-11-20; the frame background removed): the
/// `Light` mode values of its five bound roles. `KezinAuthHeroArt` paints
/// each in the colour of the current theme.
abstract final class KezinAuthHeroColors {
  /// Opaque ARGB of an exported `Light` colour → its Kezin role.
  static const Map<int, KezinAuthHeroRole> roles = {
    0xFF5726D2: KezinAuthHeroRole.brand,
    0xFFFFB84D: KezinAuthHeroRole.tertiaryContainer,
    0xFF1D1D1D: KezinAuthHeroRole.onSurface,
    0xFFFAFAFA: KezinAuthHeroRole.surface,
    0xFFFFFFFF: KezinAuthHeroRole.onPrimary,
  };
}
