import 'package:design_system/gen/assets.gen.dart';
import 'package:design_system/src/common/display/internal/kezin_cover_art_color_mapper.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_cover_art_colors.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// The default cover (BRQ-02 S1, "the default mountain cover"): the
/// `Mountains` art of `Product/Shared/ProfileHeader` on `Surface
/// Container`, its lines in `Outline Variant` and `Brand` of the current
/// theme.
///
/// Fills the box it is given and covers it, keeping the mountains at the
/// bottom; an unbounded side takes the Figma frame size
/// ([KezinSize.coverArt], 440 × 200). Decorative: excluded from semantics.
class KezinCoverArt extends StatelessWidget {
  const KezinCoverArt({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    return LayoutBuilder(
      builder: (context, constraints) => ColoredBox(
        color: scheme.surfaceContainer,
        child: SizedBox(
          width: constraints.hasBoundedWidth
              ? constraints.maxWidth
              : KezinSize.coverArt.width,
          height: constraints.hasBoundedHeight
              ? constraints.maxHeight
              : KezinSize.coverArt.height,
          child: SvgPicture(
            SvgAssetLoader(
              Assets.media.coverMountains.path,
              packageName: Assets.package,
              colorMapper: KezinCoverArtColorMapper({
                KezinCoverArtRole.outlineVariant: scheme.outlineVariant,
                KezinCoverArtRole.brand: context.kezinBrand.brand,
              }),
            ),
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}
