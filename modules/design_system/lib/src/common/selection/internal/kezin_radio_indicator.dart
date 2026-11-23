import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Radio` `Indicator`: a 24 circle with a stroke of 2, `Primary`
/// with a 12 `Selected Dot` when selected, `On Surface Variant` otherwise.
class KezinRadioIndicator extends StatelessWidget {
  const KezinRadioIndicator({required this.selected, super.key});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: CircleBorder(
          side: BorderSide(
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
            width: KezinSize.strokeEmphasized,
          ),
        ),
      ),
      child: SizedBox.square(
        dimension: KezinSize.selectionIndicator,
        child: selected
            ? Center(
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: const CircleBorder(),
                    color: scheme.primary,
                  ),
                  child: const SizedBox.square(dimension: KezinSize.radioDot),
                ),
              )
            : null,
      ),
    );
  }
}
