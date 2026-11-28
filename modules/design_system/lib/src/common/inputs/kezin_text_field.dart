import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_spinner.dart';
import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/actions/kezin_icon_button.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_control.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_label.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_owner.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_root.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_style.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_supporting.dart';
import 'package:design_system/src/common/inputs/kezin_field_availability.dart';
import 'package:design_system/src/common/inputs/kezin_field_input.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Figma `Appearance`: the component sets `Shared/TextField/Filled/*` and
/// `Shared/TextField/Outlined/*`.
enum KezinTextFieldAppearance { filled, outlined }

/// Figma `Size`: `Shared/TextField/*/Medium` (control at least 48 high,
/// padding 0 · 16) and `/Compact` (40, padding 0 · 16; its icon buttons are
/// Small).
enum KezinTextFieldSize {
  /// Mobile forms and desktop forms; pairs with Button Medium.
  medium(KezinSize.textFieldMedium, KezinSpacing.spacing0),

  /// Desktop tables, filters and toolbars; pairs with Button Small.
  compact(KezinSize.textFieldCompact, KezinSpacing.spacing0);

  const KezinTextFieldSize(this.minHeight, this.verticalPadding);

  final double minHeight;
  final double verticalPadding;
}

/// `Shared/TextField/{Filled,Outlined}/{Medium,Compact}` of page
/// `01 — Base · Shared`: single-line text entry with an external label.
///
/// Fills the width of its parent up to 840 and hugs its height: the
/// supporting line wraps and the control grows with large text.
///
/// [errorText] is Figma `Validation=Error`: it replaces the helper under the
/// field, keeps the value, rings the control in `Error` and marks the input
/// invalid for screen readers. [successText] is `Validation=Success`: a
/// check and the message, in neutral roles. `Value` Empty/Filled follows the
/// text; hover and focus are runtime states.
class KezinTextField extends StatefulWidget {
  const KezinTextField({
    required this.label,
    this.appearance = KezinTextFieldAppearance.filled,
    this.size = KezinTextFieldSize.medium,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.successText,
    this.leadingIcon,
    this.trailingIcon,
    this.showSupporting = true,
    this.showCounter = false,
    this.showClearButton = false,
    this.required = false,
    this.validating = false,
    this.availability = KezinFieldAvailability.enabled,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.autofocus = false,
    this.inputFormatters,
    this.autofillHints,
    this.maxLength,
    super.key,
  }) : assert(label != '', 'A text field needs a persistent label'),
       assert(
         !showCounter || maxLength != null,
         'The counter needs a maxLength',
       );

  /// Figma `Label`; also the accessible name of the input.
  final String label;
  final KezinTextFieldAppearance appearance;
  final KezinTextFieldSize size;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Figma `Placeholder`, shown while the value is empty. Not a label.
  final String? placeholder;

  /// Figma `Helper Text`.
  final String? helperText;

  /// Figma `Error Message`; non-null is `Validation=Error`.
  final String? errorText;

  /// Figma `Success Message`; non-null (without an error) is
  /// `Validation=Success`.
  final String? successText;

  /// Figma `Leading Icon`; null is `Show Leading Icon` off.
  final KezinIcons? leadingIcon;

  /// Figma `Trailing Icon`; null is `Show Trailing Icon` off.
  final KezinIcons? trailingIcon;

  /// Figma `Show Supporting`: false removes the helper and success line.
  /// An error message is always shown.
  final bool showSupporting;

  /// Figma `Show Counter`: `length / maxLength` under the field.
  final bool showCounter;

  /// Figma `Show Clear Button`: shown while the field is enabled and not
  /// empty; empties the text and keeps the focus.
  final bool showClearButton;

  /// Figma `Required`: asterisk after the label and required semantics.
  final bool required;

  /// Figma `Validating`: a spinner in the control.
  final bool validating;

  /// Figma `Availability`.
  final KezinFieldAvailability availability;

  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool autocorrect;
  final bool autofocus;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final int? maxLength;

  @override
  State<KezinTextField> createState() => _KezinTextFieldState();
}

class _KezinTextFieldState extends State<KezinTextField>
    with KezinFieldOwner<KezinTextField> {
  @override
  TextEditingController? get widgetController => widget.controller;

  @override
  FocusNode? get widgetFocusNode => widget.focusNode;

  void _clear() {
    controller.clear();
    widget.onChanged?.call('');
    focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final availability = widget.availability;
    final disabled = availability.isDisabled;
    final error = widget.errorText;
    final success = error == null ? widget.successText : null;
    final style = KezinFieldStyle.of(
      context.kezinColors,
      context.kezinText,
      appearance: widget.appearance,
      availability: availability,
      error: error != null,
      focused: focusNode.hasFocus,
    );
    final message =
        error ?? (widget.showSupporting ? success ?? widget.helperText : null);
    final kind = error != null
        ? KezinSupportingKind.error
        : (success != null
              ? KezinSupportingKind.success
              : KezinSupportingKind.helper);
    final maxLength = widget.maxLength;
    final counter = widget.showCounter && maxLength != null
        ? DesignSystemLocalizations.of(
            context,
          ).fieldCounter(controller.text.characters.length, maxLength)
        : null;
    final leadingIcon = widget.leadingIcon;
    final trailingIcon = widget.trailingIcon;
    final showClear =
        widget.showClearButton &&
        availability.isEnabled &&
        controller.text.isNotEmpty;

    return KezinFieldRoot(
      children: [
        KezinFieldLabel(
          label: widget.label,
          required: widget.required,
          style: style.labelStyle,
          color: style.label,
          requiredColor: style.requiredMark,
        ),
        KezinFieldControl(
          appearance: widget.appearance,
          availability: availability,
          error: error != null,
          focusNode: focusNode,
          minHeight: widget.size.minHeight,
          disabledOutline:
              widget.appearance == KezinTextFieldAppearance.outlined ||
              widget.size == KezinTextFieldSize.medium,
          padding: EdgeInsets.symmetric(
            horizontal: KezinSpacing.spacing16,
            vertical: widget.size.verticalPadding,
          ),
          child: Row(
            spacing: kezinFieldControlGap,
            children: [
              if (leadingIcon != null) KezinIcon(leadingIcon),
              Expanded(
                child: KezinFieldInput(
                  controller: controller,
                  focusNode: focusNode,
                  availability: availability,
                  label: widget.label,
                  hint: message,
                  invalid: error != null && !disabled,
                  required: widget.required,
                  inputColor: style.input,
                  placeholderColor: style.placeholder,
                  placeholder: widget.placeholder,
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  keyboardType: widget.keyboardType,
                  textInputAction: widget.textInputAction,
                  textCapitalization: widget.textCapitalization,
                  autocorrect: widget.autocorrect,
                  autofocus: widget.autofocus,
                  inputFormatters: widget.inputFormatters,
                  autofillHints: widget.autofillHints,
                  maxLength: maxLength,
                ),
              ),
              if (widget.validating)
                Semantics(
                  container: true,
                  label: DesignSystemLocalizations.of(context).actionLoading,
                  child: SizedBox.square(
                    dimension: KezinSize.icon,
                    child: Center(child: KezinActionSpinner(color: style.icon)),
                  ),
                ),
              if (success != null) const KezinIcon(KezinIcons.check),
              if (trailingIcon != null) KezinIcon(trailingIcon),
              if (showClear)
                KezinIconButton(
                  icon: KezinIcons.close,
                  type: KezinButtonType.text,
                  semanticLabel: DesignSystemLocalizations.of(
                    context,
                  ).fieldClear,
                  onPressed: _clear,
                  size: widget.size == KezinTextFieldSize.compact
                      ? KezinButtonSize.small
                      : KezinButtonSize.medium,
                ),
            ],
          ),
        ),
        if (message != null || counter != null)
          KezinFieldSupporting(
            message: message,
            kind: kind,
            disabled: disabled,
            counter: counter,
            counterColor: context.kezinColors.onSurface,
          ),
      ],
    );
  }
}
