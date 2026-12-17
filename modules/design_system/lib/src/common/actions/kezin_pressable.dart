import 'package:design_system/src/common/actions/internal/kezin_action_frame.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_style.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Makes plain content (for example the city of `Product/Mobile/Header`)
/// an action with the standard layers: `On Surface` state layer (hover 8 %,
/// press 10 %), 2 dp `Primary` focus ring, Corner/Small, at least 48 high,
/// padding 4 at the sides. Screen readers get a button named by the
/// content's text, with [semanticHint] telling what it opens.
///
/// Product cards and rows (for example `Product/Shared/ParticipantRow`)
/// pass their own [shape] and [padding]; the layers and the ring follow
/// the shape.
class KezinPressable extends StatelessWidget {
  const KezinPressable({
    required this.onPressed,
    required this.child,
    this.semanticHint,
    this.selected,
    this.shape = KezinShape.shapeSmall,
    this.padding = const EdgeInsets.symmetric(
      horizontal: KezinSpacing.spacing4,
    ),
    super.key,
  });

  final VoidCallback onPressed;
  final String? semanticHint;

  /// Announced selected state (for example a chosen place card); null
  /// announces none.
  final bool? selected;

  /// Outline of the state layer and the focus ring.
  final OutlinedBorder shape;

  /// Space between the outline and [child].
  final EdgeInsetsGeometry padding;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    return KezinActionFrame(
      style: KezinActionStyle(
        content: scheme.onSurface,
        stateLayer: scheme.onSurface,
        focusRing: scheme.primary,
      ),
      shape: shape,
      enabled: true,
      onTap: onPressed,
      semanticHint: semanticHint,
      selected: selected,
      minSize: const Size(0, KezinSize.touchTargetMobile),
      padding: padding,
      child: Align(widthFactor: 1, heightFactor: 1, child: child),
    );
  }
}
