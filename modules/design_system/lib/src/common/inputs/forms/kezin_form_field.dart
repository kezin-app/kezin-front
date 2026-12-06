import 'dart:ui' show SemanticsValidationResult;

import 'package:design_system/src/common/inputs/internal/kezin_field_label.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_root.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_style.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_supporting.dart';
import 'package:design_system/src/common/inputs/kezin_field_availability.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/FormField`: a label with the required asterisk above any
/// [control] (Figma `Control` instance swap) and the supporting message
/// below, 8 apart.
///
/// [errorText] replaces [supportingText] in `Error`; [successText] replaces
/// it in neutral roles. The control and its message are one semantics node
/// named by [label], marked invalid on error. The error, success and
/// availability of a custom [control] are not passed to it: give the control
/// its own state.
class KezinFormField extends StatelessWidget {
  const KezinFormField({
    required this.label,
    required this.control,
    this.supportingText,
    this.errorText,
    this.successText,
    this.showSupporting = true,
    this.required = false,
    this.availability = KezinFieldAvailability.enabled,
    super.key,
  }) : assert(label != '', 'A form field needs a label');

  /// Figma `Label`.
  final String label;

  /// Figma `Control`.
  final Widget control;

  /// Figma `Supporting Text`.
  final String? supportingText;

  /// Figma `Supporting / Error`; non-null is `Validation=Error`.
  final String? errorText;

  /// Figma `Supporting / Success`; non-null is `Validation=Success`.
  final String? successText;

  /// Figma `Show Supporting`; an error is always shown.
  final bool showSupporting;

  /// Figma `Required`.
  final bool required;

  /// Figma `Availability`.
  final KezinFieldAvailability availability;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final disabled = availability.isDisabled;
    final error = errorText;
    final message =
        error ?? (showSupporting ? successText ?? supportingText : null);
    final labelColor = scheme.onSurfaceVariant;

    return Semantics(
      container: true,
      label: label,
      hint: message,
      isRequired: required,
      enabled: !disabled,
      readOnly: availability.isReadOnly,
      validationResult: error != null && !disabled
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      child: KezinFieldRoot(
        children: [
          // The container node above already carries the label, the hint
          // and the validation result, so the visible texts stay out of
          // semantics instead of being announced twice.
          ExcludeSemantics(
            child: KezinFieldLabel(
              label: label,
              required: required,
              style: context.kezinText.labelMedium,
              color: disabled
                  ? labelColor.withValues(alpha: KezinState.disabledContent)
                  : labelColor,
              requiredColor: scheme.error,
            ),
          ),
          control,
          if (message != null)
            ExcludeSemantics(
              child: KezinFieldSupporting(
                message: message,
                kind: error != null
                    ? KezinSupportingKind.error
                    : (successText != null
                          ? KezinSupportingKind.success
                          : KezinSupportingKind.helper),
                disabled: disabled,
              ),
            ),
        ],
      ),
    );
  }
}
