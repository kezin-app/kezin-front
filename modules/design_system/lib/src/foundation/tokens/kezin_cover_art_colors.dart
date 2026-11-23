/// The colour role a paint of the default cover art (`Mountains` in
/// `Product/Shared/ProfileHeader`) is bound to in Figma.
enum KezinCoverArtRole { outlineVariant, brand }

/// The colours of the unmodified Figma SVG export of the default cover
/// art (`Mountains`, read 2026-11-20): `Outline Variant` and `Brand` of
/// the `Light` mode. `KezinCoverArt` paints each in the colour of the
/// current theme.
abstract final class KezinCoverArtColors {
  /// Opaque ARGB of an exported `Light` colour → its Kezin role.
  static const Map<int, KezinCoverArtRole> roles = {
    0xFFC8C8C8: KezinCoverArtRole.outlineVariant,
    0xFF5726D2: KezinCoverArtRole.brand,
  };
}
