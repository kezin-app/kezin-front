import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/actions/kezin_toggle_icon_button.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_control.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_label.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_owner.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_root.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_style.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_supporting.dart';
import 'package:design_system/src/common/inputs/kezin_field_availability.dart';
import 'package:design_system/src/common/inputs/kezin_field_input.dart';
import 'package:design_system/src/common/inputs/kezin_text_field.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/theme/kezin_desktop_theme.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/PasswordField`: a Filled Medium text field whose value is hidden
/// with dots, and a 48 × 48 `Visibility Toggle` at the end.
///
/// The toggle is named "Show password" / "Hide password" and reports its
/// toggled state; read-only hides it, disabled disables it. Autocorrect and
/// suggestions are off. The control is 56 high around the toggle, 48 like
/// the other fields under [KezinDesktopTheme]. [errorText] replaces the helper
/// and keeps the value; [successText] (for example, passwords match) shows a
/// check.
class KezinPasswordField extends StatefulWidget {
  const KezinPasswordField({
    required this.label,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.successText,
    this.showSupporting = true,
    this.showVisibilityToggle = true,
    this.required = false,
    this.availability = KezinFieldAvailability.enabled,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.autofocus = false,
    this.newPassword = false,
    super.key,
  }) : assert(label != '', 'A password field needs a persistent label');

  /// Figma `Label`.
  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Figma `Placeholder`.
  final String? placeholder;

  /// Figma `Helper Text`: the password rules.
  final String? helperText;

  /// Figma `Error Message`.
  final String? errorText;

  /// Success message, `Validation=Success`.
  final String? successText;

  /// Figma `Show Supporting`.
  final bool showSupporting;

  /// Figma `Show Visibility Toggle`.
  final bool showVisibilityToggle;

  /// Figma `Required`.
  final bool required;

  /// Figma `Availability`.
  final KezinFieldAvailability availability;

  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final bool autofocus;

  /// Autofill hint: a new password instead of the current one.
  final bool newPassword;

  @override
  State<KezinPasswordField> createState() => _KezinPasswordFieldState();
}

class _KezinPasswordFieldState extends State<KezinPasswordField>
    with KezinFieldOwner<KezinPasswordField> {
  bool _visible = false;

  @override
  TextEditingController? get widgetController => widget.controller;

  @override
  FocusNode? get widgetFocusNode => widget.focusNode;

  @override
  Widget build(BuildContext context) {
    final l10n = DesignSystemLocalizations.of(context);
    final availability = widget.availability;
    final disabled = availability.isDisabled;
    final error = widget.errorText;
    final success = error == null ? widget.successText : null;
    final style = KezinFieldStyle.of(
      context.kezinColors,
      context.kezinText,
      appearance: KezinTextFieldAppearance.filled,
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
          appearance: KezinTextFieldAppearance.filled,
          availability: availability,
          error: error != null,
          focusNode: focusNode,
          minHeight: KezinSize.textFieldMedium,
          padding: EdgeInsets.symmetric(
            horizontal: KezinSpacing.spacing16,
            vertical: KezinDesktopTheme.of(context)
                ? KezinSpacing.spacing0
                : KezinSpacing.spacing4,
          ),
          child: Row(
            spacing: kezinFieldControlGap,
            children: [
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
                  obscureText: !_visible,
                  autocorrect: false,
                  enableSuggestions: false,
                  keyboardType: TextInputType.visiblePassword,
                  autofillHints: [
                    if (widget.newPassword)
                      AutofillHints.newPassword
                    else
                      AutofillHints.password,
                  ],
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  textInputAction: widget.textInputAction,
                  autofocus: widget.autofocus,
                ),
              ),
              if (success != null) const KezinIcon(KezinIcons.check),
              if (widget.showVisibilityToggle && !availability.isReadOnly)
                KezinToggleIconButton(
                  selected: _visible,
                  unselectedIcon: KezinIcons.visibility,
                  selectedIcon: KezinIcons.visibilityOff,
                  semanticLabel: _visible
                      ? l10n.passwordHide
                      : l10n.passwordShow,
                  onChanged: disabled
                      ? null
                      : (visible) => setState(() => _visible = visible),
                ),
            ],
          ),
        ),
        if (message != null)
          KezinFieldSupporting(
            message: message,
            kind: kind,
            disabled: disabled,
          ),
      ],
    );
  }
}
