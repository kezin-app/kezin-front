import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:material_ui/material_ui.dart';

/// The 32 × 4 `Handle` of `Mobile/BottomSheet` in `Outline Variant`. Only
/// a visual cue: dragging works on the whole sheet, and screen readers
/// close it with the close button, an action or the barrier.
class KezinDragHandle extends StatelessWidget {
  const KezinDragHandle({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.kezinColors.outlineVariant,
          borderRadius: KezinShape.radiusFull,
        ),
        child: const SizedBox(
          width: KezinSize.dragHandleWidth,
          height: KezinSize.dragHandleHeight,
        ),
      ),
    ),
  );
}
