import 'package:design_system/src/foundation/illustrations/kezin_illustration_art.dart';
import 'package:design_system/src/foundation/illustrations/kezin_recolored_svg.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:material_ui/material_ui.dart';

/// The welcome art of `Product/Shared/AuthHero` (`61509:1649`): a meeting
/// point in `Brand` with people and four interest badges joined by dotted
/// routes, painted in the colours of the current theme.
///
/// The SVG file and its role map are the [art] the caller passes: the design
/// system holds no art file.
///
/// Takes the width it is given at the Figma 392 × 340 ratio
/// ([KezinSize.authHero]); with an unbounded width it is 392 × 340.
/// Decorative, excluded from semantics.
/// Static:
/// the Figma motion (badges float, routes march, the point pulses) is not
/// built yet.
class KezinAuthHeroArt extends StatelessWidget {
  const KezinAuthHeroArt(this.art, {super.key});

  final KezinIllustrationArt art;

  @override
  Widget build(BuildContext context) {
    final picture = KezinRecoloredSvg(art);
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
