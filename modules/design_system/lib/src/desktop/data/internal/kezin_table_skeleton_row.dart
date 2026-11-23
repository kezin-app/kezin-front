import 'package:design_system/src/desktop/data/internal/kezin_table_columns_layout.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `.Desktop/Internal/TableRowSkeleton`: one 16 high Corner/Extra-small
/// `Surface Container Highest` bone per column (padding 8 · 24), a 16 × 16
/// bone in the selection column (padding 8 · 20), 64 high with the row
/// divider. Decorative: the table announces the loading state.
class KezinTableSkeletonRow extends StatelessWidget {
  const KezinTableSkeletonRow({required this.layout, super.key});

  final KezinTableColumnsLayout layout;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final bone = BoxDecoration(
      color: scheme.surfaceContainerHighest,
      borderRadius: KezinShape.radiusExtraSmall,
    );
    return Container(
      width: layout.width,
      height: KezinSize.tableRow,
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          bottom: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          if (layout.selection)
            SizedBox(
              width: KezinSize.tableSelectionColumn,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: KezinSpacing.spacing20,
                  ),
                  child: DecoratedBox(
                    decoration: bone,
                    child: const SizedBox.square(
                      dimension: KezinSize.skeletonBone,
                    ),
                  ),
                ),
              ),
            ),
          for (final width in layout.widths)
            SizedBox(
              width: width,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: KezinSpacing.spacing24,
                ),
                child: DecoratedBox(
                  decoration: bone,
                  child: const SizedBox(
                    width: double.infinity,
                    height: KezinSize.skeletonBone,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
