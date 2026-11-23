import 'package:design_system/gen/assets.gen.dart';
import 'package:design_system/src/common/display/internal/kezin_auth_hero_color_mapper.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_auth_hero_colors.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// The welcome art of `Product/Shared/AuthHero` (`61509:1649`): a meeting
/// point in `Brand` with people and four interest badges joined by dotted
/// routes, painted in `Brand`, `Tertiary Container`, `On Surface`,
/// `Surface` and `On Primary` of the current theme.
///
/// Takes the width it is given at the Figma 392 × 340 ratio
/// ([KezinSize.authHero]); with an unbounded width it is 392 × 340.
/// Decorative, excluded from semantics.
/// Static:
/// the Figma motion (badges float, routes march, the point pulses) is not
/// built yet.
class KezinAuthHeroArt extends StatelessWidget {
  const KezinAuthHeroArt({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final picture = SvgPicture(
      SvgAssetLoader(
        Assets.media.authHero.path,
        packageName: Assets.package,
        colorMapper: KezinAuthHeroColorMapper({
          KezinAuthHeroRole.brand: context.kezinBrand.brand,
          KezinAuthHeroRole.tertiaryContainer: scheme.tertiaryContainer,
          KezinAuthHeroRole.onSurface: scheme.onSurface,
          KezinAuthHeroRole.surface: scheme.surface,
          KezinAuthHeroRole.onPrimary: scheme.onPrimary,
        }),
      ),
      excludeFromSemantics: true,
    );
    return LayoutBuilder(
      builder: (context, constraints) => constraints.hasBoundedWidth
          ? AspectRatio(
              aspectRatio: KezinSize.authHero.aspectRatio,
              child: picture,
            )
          : SizedBox.fromSize(size: KezinSize.authHero, child: picture),
    );
  }
}
