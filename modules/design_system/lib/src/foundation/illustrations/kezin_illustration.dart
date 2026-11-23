import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/illustrations/internal/kezin_illustration_color_mapper.dart';
import 'package:design_system/src/foundation/illustrations/kezin_illustrations.dart';
import 'package:design_system/src/foundation/tokens/kezin_illustration_colors.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Illustration/Status`: one status scene, without a background,
/// in the colours of the current theme.
///
/// The Figma paints are bound to `Schemes/*` variables. Those of the Kezin
/// `Light` mode are drawn in that role of `context.kezinColors` (and
/// `Brand` of `context.kezinBrand`), so the scene follows Light and Dark.
/// `Success`, `Warning` and `Info` are pinned in Figma to the Green,
/// Yellow and Blue palettes; they keep those Figma colours (their `DT`
/// values in a dark theme). The size is
/// [width] × 3/4 of it (Figma 240 × 180; resized proportionally).
///
/// Decorative by default: with no [semanticLabel] (or an empty one) it is
/// excluded from semantics.
class KezinIllustration extends StatelessWidget {
  const KezinIllustration(
    this.illustration, {
    this.width = KezinSize.illustrationWidth,
    this.semanticLabel,
    super.key,
  }) : assert(
         width > 0 && width < double.infinity,
         'An illustration needs a finite positive width',
       );

  final KezinIllustrations illustration;

  /// Width in dp; the height keeps the Figma 4 : 3 ratio.
  final double width;

  /// Announced by screen readers; null or empty leaves the scene
  /// decorative.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final semanticLabel = this.semanticLabel;
    final labelled = semanticLabel != null && semanticLabel.isNotEmpty;
    final mapper = KezinIllustrationColorMapper(
      dark: scheme.brightness == Brightness.dark,
      {
        KezinIllustrationRole.onSurface: scheme.onSurface,
        KezinIllustrationRole.surface: scheme.surface,
        KezinIllustrationRole.tertiaryContainer: scheme.tertiaryContainer,
        KezinIllustrationRole.error: scheme.error,
        KezinIllustrationRole.brand: context.kezinBrand.brand,
      },
    );

    return SvgPicture(
      SvgAssetLoader(
        illustration.assetPath,
        packageName: KezinIllustrations.package,
        colorMapper: mapper,
      ),
      width: width,
      height: width * KezinSize.illustrationAspect,
      semanticsLabel: labelled ? semanticLabel : null,
      excludeFromSemantics: !labelled,
    );
  }
}
