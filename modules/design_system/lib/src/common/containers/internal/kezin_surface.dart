import 'package:design_system/src/common/containers/kezin_container.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:material_ui/material_ui.dart';

/// The surface of `Shared/Container`, `Shared/Card` and `Shared/Callout`:
/// Corner/Large, the fill and elevation of [appearance], [child] clipped to
/// the corners, and on top of it the `Outline Variant` stroke (outlined)
/// and the optional 2 dp inner focus ring, so content never covers them.
///
/// [background] replaces the fill of the appearance (the card's hovered
/// and pressed variants, the callout's `Surface Container`).
class KezinSurface extends StatelessWidget {
  const KezinSurface({
    required this.appearance,
    required this.child,
    this.background,
    this.focusRing = false,
    super.key,
  });

  final KezinContainerAppearance appearance;
  final Color? background;
  final bool focusRing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final fill =
        background ??
        switch (appearance) {
          KezinContainerAppearance.filled => scheme.surfaceContainerLow,
          KezinContainerAppearance.outlined => scheme.surface,
          KezinContainerAppearance.elevated => scheme.surface,
        };

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: fill,
        shape: KezinShape.shapeLarge,
        shadows: appearance == KezinContainerAppearance.elevated
            ? context.kezinElevations.level1
            : const [],
      ),
      child: DecoratedBox(
        decoration: focusRing
            ? ShapeDecoration(
                shape: KezinShape.shapeLarge.copyWith(
                  side: context.kezinElevations.focusIndicator,
                ),
              )
            : const BoxDecoration(),
        position: DecorationPosition.foreground,
        child: DecoratedBox(
          decoration: appearance == KezinContainerAppearance.outlined
              ? ShapeDecoration(
                  shape: KezinShape.shapeLarge.copyWith(
                    side: BorderSide(
                      color: scheme.outlineVariant,
                      // The token decides the width, not Flutter's default.
                      // ignore: avoid_redundant_argument_values
                      width: KezinSize.strokeDefault,
                    ),
                  ),
                )
              : const BoxDecoration(),
          position: DecorationPosition.foreground,
          child: ClipRRect(borderRadius: KezinShape.radiusLarge, child: child),
        ),
      ),
    );
  }
}
