import 'package:design_system/src/common/containers/internal/kezin_finite_width.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Inset` of `Shared/Divider`.
enum KezinDividerInset {
  none,

  /// 16 on the leading side (left in LTR, right in RTL).
  start,

  /// 16 on both sides.
  both,
}

/// `Shared/Divider`: a 1 dp `Outline Variant` line that fills the width
/// its parent gives (64 where the width is unbounded).
///
/// Decorative: it is hidden from screen readers and never focusable.
class KezinDivider extends StatelessWidget {
  const KezinDivider({this.inset = KezinDividerInset.none, super.key});

  final KezinDividerInset inset;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Padding(
      padding: EdgeInsetsDirectional.only(
        start: inset == KezinDividerInset.none ? 0 : KezinSpacing.spacing16,
        end: inset == KezinDividerInset.both ? KezinSpacing.spacing16 : 0,
      ),
      child: KezinFiniteWidth(
        fallback: KezinSize.dividerMinWidth,
        child: SizedBox(
          width: double.infinity,
          height: KezinSize.strokeDefault,
          child: ColoredBox(color: context.kezinColors.outlineVariant),
        ),
      ),
    ),
  );
}
