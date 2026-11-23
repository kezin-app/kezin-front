import 'package:design_system/src/common/selection/kezin_checkbox.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Checkbox` `Indicator`: 24 × 24, Corner/Extra-small, stroke 2;
/// filled `Primary` with an `On Primary` check (18) or bar (12 × 2) when
/// not unchecked, `On Surface Variant` outline when unchecked.
class KezinCheckboxIndicator extends StatelessWidget {
  const KezinCheckboxIndicator({required this.selection, super.key});

  final KezinCheckboxSelection selection;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final filled = selection != KezinCheckboxSelection.unchecked;
    final stroke = filled ? scheme.primary : scheme.onSurfaceVariant;

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: filled ? scheme.primary : null,
        shape: KezinShape.shapeExtraSmall.copyWith(
          side: BorderSide(color: stroke, width: KezinSize.strokeEmphasized),
        ),
      ),
      child: SizedBox.square(
        dimension: KezinSize.selectionIndicator,
        child: Center(
          child: switch (selection) {
            KezinCheckboxSelection.unchecked => null,
            KezinCheckboxSelection.checked => KezinIcon(
              KezinIcons.check,
              size: KezinSize.checkboxMark,
              color: scheme.onPrimary,
            ),
            KezinCheckboxSelection.indeterminate => SizedBox(
              width: KezinSize.checkboxDashWidth,
              height: KezinSize.checkboxDashHeight,
              child: ColoredBox(color: scheme.onPrimary),
            ),
          },
        ),
      ),
    );
  }
}
