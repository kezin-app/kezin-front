import 'package:design_system/src/common/lists/internal/kezin_list_group_scope.dart';
import 'package:design_system/src/common/lists/kezin_grouped_row.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Row [index] of [count] in a group: the divider above it (none above the
/// first) and the row in its corner scope.
class KezinListGroupItem extends StatelessWidget {
  const KezinListGroupItem({
    required this.index,
    required this.count,
    required this.child,
    this.rounded = false,
    super.key,
  });

  final int index;
  final int count;
  final Widget child;

  /// The group has Corner/Extra-large corners.
  final bool rounded;

  @override
  Widget build(BuildContext context) {
    const corner = Radius.circular(KezinShape.large);
    const roundedCorner = Radius.circular(KezinShape.extraLarge);
    final radius = rounded ? roundedCorner : corner;
    final row = KezinListGroupScope(
      radius: BorderRadius.vertical(
        top: index == 0 ? radius : Radius.zero,
        bottom: index == count - 1 ? radius : Radius.zero,
      ),
      child: child,
    );
    if (index == 0) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Divider(below: child),
        row,
      ],
    );
  }
}

/// `Divider N`: 1 dp `Outline Variant`, 16 from the end and, from the
/// start, where the text of the row [below] begins.
class _Divider extends StatelessWidget {
  const _Divider({required this.below});

  final Widget below;

  @override
  Widget build(BuildContext context) {
    final leading = switch (below) {
      KezinGroupedRow(:final hasLeading) => hasLeading,
      _ => false,
    };
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: leading
            ? KezinSpacing.spacing16 +
                  KezinSize.settingsLeading +
                  KezinSpacing.spacing12
            : KezinSpacing.spacing16,
        end: KezinSpacing.spacing16,
      ),
      child: SizedBox(
        height: KezinSize.strokeDefault,
        child: ColoredBox(color: context.kezinColors.outlineVariant),
      ),
    );
  }
}
