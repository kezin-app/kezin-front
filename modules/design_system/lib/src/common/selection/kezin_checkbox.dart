import 'package:design_system/src/common/inputs/kezin_field_availability.dart';
import 'package:design_system/src/common/selection/internal/kezin_checkbox_indicator.dart';
import 'package:design_system/src/common/selection/internal/kezin_selection_control.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Selection` of `Shared/Checkbox`.
enum KezinCheckboxSelection {
  unchecked,
  checked,

  /// Partial selection of a group; only the caller sets it.
  indeterminate,
}

/// `Shared/Checkbox`: an independent multi-selection.
///
/// A tap, Space or Enter calls [onChanged] with true from Unchecked and
/// Indeterminate and with false from Checked. With a [label] the row fills
/// its parent, wraps its text and is the tap target; without one the
/// control is 48 × 48 and [semanticLabel] names it.
class KezinCheckbox extends StatelessWidget {
  const KezinCheckbox({
    required this.selection,
    required this.onChanged,
    this.availability = KezinFieldAvailability.enabled,
    this.label,
    this.description,
    this.semanticLabel,
    super.key,
  }) : assert(
         (label ?? semanticLabel ?? '') != '',
         'A checkbox needs a label or a semanticLabel',
       ),
       assert(
         description == null || label != null,
         'A description needs a label',
       );

  /// Figma `Selection`.
  final KezinCheckboxSelection selection;

  final ValueChanged<bool> onChanged;

  /// Figma `Availability`.
  final KezinFieldAvailability availability;

  /// Figma `Label`; null is `Label=Off`.
  final String? label;

  /// Figma `Description`; null is `Show Description=false`.
  final String? description;

  /// Accessible name when there is no [label].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final checked = selection == KezinCheckboxSelection.checked;
    return KezinSelectionControl(
      availability: availability,
      onActivate: () => onChanged(!checked),
      indicator: KezinCheckboxIndicator(selection: selection),
      // The ring sits 4 outside the box, so its corner grows by the same 4.
      ringShape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(KezinShape.extraSmall + KezinSpacing.spacing4),
        ),
      ),
      // Figma draws an `On Primary` ring around a filled box, which is
      // invisible on the surface; `Primary` keeps it visible.
      ringColor: scheme.primary,
      targetSize: const Size.square(KezinSize.touchTargetMobile),
      label: label,
      description: description,
      semanticLabel: semanticLabel,
      checked: checked,
      mixed: selection == KezinCheckboxSelection.indeterminate,
    );
  }
}
