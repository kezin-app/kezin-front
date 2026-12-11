import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:material_ui/material_ui.dart';

/// Horizontal placement of a `Desktop/Table` column's header and cells,
/// in the reading direction.
enum KezinTableAlignment {
  start(AlignmentDirectional.centerStart, TextAlign.start),
  center(AlignmentDirectional.center, TextAlign.center),
  end(AlignmentDirectional.centerEnd, TextAlign.end);

  const KezinTableAlignment(this.alignment, this.textAlign);

  /// The vertically centred alignment of the cell content.
  final AlignmentDirectional alignment;

  /// How the lines of a wrapped header label line up.
  final TextAlign textAlign;
}

/// Builds the cell of [row] in one column, usually a `KezinTableCell`.
typedef KezinTableCellBuilder<T> = Widget Function(BuildContext context, T row);

/// One column of `KezinTable`: its header label, width and the cell of
/// each row.
///
/// [width] is the Figma column width (the `.Desktop/Internal/TableCell`
/// kinds are 320 User, 160 Status, 200 Date, 256 Text, 128 Actions); the
/// column keeps it and the table scrolls horizontally when the columns are
/// wider than the table. A column with [flex] also takes its share of the
/// space left over when the table is wider. With [onSort] the header is a
/// button; the table marks the sorted column.
@immutable
class KezinTableColumn<T> {
  const KezinTableColumn({
    required this.label,
    required this.cellBuilder,
    this.width = KezinSize.tableColumnDefault,
    this.flex,
    this.alignment = KezinTableAlignment.start,
    this.onSort,
  }) : assert(width > 0, 'A column needs a width'),
       assert(flex == null || flex > 0, 'flex must be positive');

  /// Figma `Column label`.
  final String label;

  final KezinTableCellBuilder<T> cellBuilder;
  final double width;
  final int? flex;
  final KezinTableAlignment alignment;

  /// Called when the header is activated; null makes the column unsortable.
  final VoidCallback? onSort;
}
