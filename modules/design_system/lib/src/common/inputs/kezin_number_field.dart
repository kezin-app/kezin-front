import 'dart:ui' show SemanticsValidationResult;

import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/actions/kezin_icon_button.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_label.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_root.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_style.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_supporting.dart';
import 'package:design_system/src/common/inputs/kezin_field_availability.dart';
import 'package:design_system/src/common/inputs/kezin_text_field.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/NumberField`: an integer stepper row. On the start side the
/// label (with the required asterisk) and the helper or error, at least 120
/// wide; 16 apart, on the end side Secondary `Decrement` and `Increment`
/// icon buttons (48 × 48) around the value in `title/large`, at least 32
/// wide.
///
/// Each tap changes [value] by [step] within [min]…[max]; the button at a
/// limit is disabled. Read-only and disabled disable both buttons.
/// Screen readers get one adjustable value named by [label].
class KezinNumberField extends StatelessWidget {
  const KezinNumberField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max,
    this.step = 1,
    this.helperText,
    this.errorText,
    this.showSupporting = true,
    this.required = false,
    this.availability = KezinFieldAvailability.enabled,
    super.key,
  }) : assert(label != '', 'A number field needs a label'),
       assert(step > 0, 'The step must be positive'),
       assert(max == null || max >= min, 'max must not be below min'),
       assert(
         value >= min && (max == null || value <= max),
         'value must be within min…max',
       );

  /// Figma `Label`.
  final String label;

  /// Figma `Value`.
  final int value;
  final ValueChanged<int>? onChanged;
  final int min;
  final int? max;
  final int step;

  /// Figma `Helper Text`, for example the allowed range.
  final String? helperText;

  /// Figma `Error Message`; non-null is `Validation=Error`.
  final String? errorText;

  /// Figma `Show Supporting`.
  final bool showSupporting;

  /// Figma `Required`.
  final bool required;

  /// Figma `Availability`.
  final KezinFieldAvailability availability;

  int? get _decreased => value - step >= min ? value - step : null;

  int? get _increased {
    final max = this.max;
    return max == null || value + step <= max ? value + step : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DesignSystemLocalizations.of(context);
    final scheme = context.kezinColors;
    final disabled = availability.isDisabled;
    final error = errorText;
    final style = KezinFieldStyle.of(
      scheme,
      context.kezinText,
      appearance: KezinTextFieldAppearance.filled,
      availability: availability,
      error: error != null,
      focused: false,
    );
    final message = error ?? (showSupporting ? helperText : null);
    final onChanged = availability.isEnabled ? this.onChanged : null;
    final decreased = _decreased;
    final increased = _increased;
    final valueColor = disabled
        ? scheme.onSurface.withValues(alpha: KezinState.disabledContent)
        : scheme.onSurface;

    return KezinFieldRoot(
      children: [
        Semantics(
          container: true,
          label: label,
          hint: message,
          value: '$value',
          isRequired: required,
          enabled: !disabled,
          readOnly: availability.isReadOnly,
          validationResult: error != null && !disabled
              ? SemanticsValidationResult.invalid
              : SemanticsValidationResult.none,
          increasedValue: increased == null ? null : '$increased',
          decreasedValue: decreased == null ? null : '$decreased',
          onIncrease: onChanged == null || increased == null
              ? null
              : () => onChanged(increased),
          onDecrease: onChanged == null || decreased == null
              ? null
              : () => onChanged(decreased),
          child: Row(
            spacing: KezinSpacing.spacing16,
            children: [
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: KezinSize.numberFieldTextMinWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: KezinSpacing.spacing4,
                    children: [
                      KezinFieldLabel(
                        label: label,
                        required: required,
                        style: style.labelStyle,
                        color: style.label,
                        requiredColor: style.requiredMark,
                      ),
                      if (message != null)
                        KezinFieldSupporting(
                          message: message,
                          kind: error != null
                              ? KezinSupportingKind.error
                              : KezinSupportingKind.helper,
                          disabled: disabled,
                        ),
                    ],
                  ),
                ),
              ),
              // The steppers act through the adjustable node above.
              ExcludeSemantics(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: KezinSize.textFieldMedium,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: KezinSpacing.spacing4,
                    children: [
                      KezinIconButton(
                        icon: KezinIcons.remove,
                        type: KezinButtonType.secondary,
                        semanticLabel: l10n.numberDecrease,
                        onPressed: onChanged == null || decreased == null
                            ? null
                            : () => onChanged(decreased),
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: KezinSize.numberFieldValueMinWidth,
                        ),
                        child: ExcludeSemantics(
                          child: Text(
                            '$value',
                            textAlign: TextAlign.center,
                            style: context.kezinText.titleLarge?.copyWith(
                              color: valueColor,
                            ),
                          ),
                        ),
                      ),
                      KezinIconButton(
                        icon: KezinIcons.add,
                        type: KezinButtonType.secondary,
                        semanticLabel: l10n.numberIncrease,
                        onPressed: onChanged == null || increased == null
                            ? null
                            : () => onChanged(increased),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
