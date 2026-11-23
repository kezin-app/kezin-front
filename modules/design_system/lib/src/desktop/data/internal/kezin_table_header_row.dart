import 'package:design_system/src/desktop/data/internal/kezin_table_columns_layout.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:material_ui/material_ui.dart';

/// The header row of `Desktop/Table`: at least 56 high on `Surface
/// Container Low`, the cells laid out with the shared column [layout].
class KezinTableHeaderRow extends StatelessWidget {
  const KezinTableHeaderRow({
    required this.layout,
    required this.cells,
    super.key,
  });

  final KezinTableColumnsLayout layout;

  /// The selection header cell (when the layout has one) and one
  /// `KezinTableHeaderCell` per column.
  final List<Widget> cells;

  @override
  Widget build(BuildContext context) => Container(
    width: layout.width,
    constraints: const BoxConstraints(minHeight: KezinSize.tableHeaderRow),
    color: context.kezinColors.surfaceContainerLow,
    child: Semantics(
      container: true,
      explicitChildNodes: true,
      child: Row(children: cells),
    ),
  );
}
