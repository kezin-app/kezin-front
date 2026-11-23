import 'package:design_system/src/common/inputs/kezin_field_availability.dart';
import 'package:design_system/src/common/selection/kezin_checkbox.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `.Desktop/Internal/TableCell` Kind=Selection and the selection header
/// cell: a 48 `Shared/Checkbox` in the 56 column, padding 4 at the sides.
///
/// The checkbox is not a Tab stop of its own: the row (Space) or the
/// header row reach it from the keyboard; pointers and screen readers use
/// it directly under [semanticLabel].
class KezinTableSelectionCell extends StatelessWidget {
  const KezinTableSelectionCell({
    required this.selection,
    required this.semanticLabel,
    required this.onChanged,
    this.enabled = true,
    this.focusable = false,
    super.key,
  });

  final KezinCheckboxSelection selection;
  final String semanticLabel;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  /// Whether the checkbox takes keyboard focus (the header cell does).
  final bool focusable;

  @override
  Widget build(BuildContext context) {
    final checkbox = KezinCheckbox(
      selection: selection,
      semanticLabel: semanticLabel,
      availability: enabled
          ? KezinFieldAvailability.enabled
          : KezinFieldAvailability.disabled,
      onChanged: onChanged,
    );
    return SizedBox(
      width: KezinSize.tableSelectionColumn,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: KezinSpacing.spacing4),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: focusable ? checkbox : ExcludeFocus(child: checkbox),
        ),
      ),
    );
  }
}
