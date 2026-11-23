import 'package:design_system/src/foundation/tokens/kezin_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Layer 4. Figma `Schemes/Brand` and `Schemes/On Brand`; `ColorScheme` has
/// no brand role.
@immutable
final class KezinBrandColors extends ThemeExtension<KezinBrandColors> {
  const KezinBrandColors({required this.brand, required this.onBrand});

  KezinBrandColors.fromPalette(KezinPalette palette)
    : brand = palette.brand,
      onBrand = palette.onBrand;

  final Color brand;
  final Color onBrand;

  static final KezinBrandColors light = KezinBrandColors.fromPalette(
    KezinPalette.light,
  );
  static final KezinBrandColors dark = KezinBrandColors.fromPalette(
    KezinPalette.dark,
  );

  @override
  KezinBrandColors copyWith({Color? brand, Color? onBrand}) => KezinBrandColors(
    brand: brand ?? this.brand,
    onBrand: onBrand ?? this.onBrand,
  );

  @override
  KezinBrandColors lerp(KezinBrandColors? other, double t) {
    if (other == null) return this;
    return KezinBrandColors(
      brand: Color.lerp(brand, other.brand, t) ?? brand,
      onBrand: Color.lerp(onBrand, other.onBrand, t) ?? onBrand,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is KezinBrandColors &&
          other.brand == brand &&
          other.onBrand == onBrand;

  @override
  int get hashCode => Object.hash(brand, onBrand);
}
