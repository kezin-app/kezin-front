import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/actions/internal/kezin_touch_target.dart';
import 'package:design_system/src/common/inputs/internal/kezin_country_flag.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_control.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_label.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_owner.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_root.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_style.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_supporting.dart';
import 'package:design_system/src/common/inputs/internal/kezin_phone_formatter.dart';
import 'package:design_system/src/common/inputs/kezin_field_availability.dart';
import 'package:design_system/src/common/inputs/kezin_field_input.dart';
import 'package:design_system/src/common/inputs/kezin_text_field.dart';
import 'package:design_system/src/common/inputs/phone/kezin_country.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/PhoneField`: a phone number with its country, in the Filled
/// Medium style.
///
/// The control starts with the `Country code` button (flag, dial code and a
/// chevron) that calls [onCountryPressed] — the caller opens a sheet or a
/// menu with `KezinCountryList` — then a divider and the number in the mask
/// of [country]. Typed, pasted (`+7 …`, `8 …`) and autofilled numbers are
/// normalized; digits always run left to right.
///
/// [controller] holds the masked national number; [onChanged] reports the
/// E.164 value (`+77771234567`, empty when there are no digits). Length and
/// format rules belong to the caller, which shows its own [errorText].
/// Read-only hides the chevron and the country button does nothing.
class KezinPhoneField extends StatefulWidget {
  const KezinPhoneField({
    required this.label,
    this.country = KezinCountry.fallback,
    this.onCountryPressed,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.successText,
    this.showSupporting = true,
    this.showCountrySelector = true,
    this.required = false,
    this.availability = KezinFieldAvailability.enabled,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.autofocus = false,
    this.scrollPadding = KezinFieldInput.defaultScrollPadding,
    super.key,
  }) : assert(label != '', 'A phone field needs a persistent label');

  /// Figma `Label`.
  final String label;

  /// The selected country: Figma `Country Code` and the mask.
  final KezinCountry country;

  /// Tap on the country button; null keeps the country fixed.
  final VoidCallback? onCountryPressed;

  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Figma `Placeholder`, for example «777 000 00 00».
  final String? placeholder;

  /// Figma `Helper Text`.
  final String? helperText;

  /// Figma `Error Message`; non-null is `Validation=Error`.
  final String? errorText;

  /// Success message (`Validation=Success`), for example a confirmed number.
  final String? successText;

  /// Figma `Show Supporting`.
  final bool showSupporting;

  /// Figma `Show Country Selector`: false hides the chevron and keeps the
  /// country fixed.
  final bool showCountrySelector;

  /// Figma `Required`.
  final bool required;

  /// Figma `Availability`.
  final KezinFieldAvailability availability;

  /// The E.164 value after every edit.
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final bool autofocus;

  /// The space kept visible around the caret when the keyboard opens, for
  /// example the button under the field.
  final EdgeInsets scrollPadding;

  @override
  State<KezinPhoneField> createState() => _KezinPhoneFieldState();
}

class _KezinPhoneFieldState extends State<KezinPhoneField>
    with KezinFieldOwner<KezinPhoneField> {
  @override
  TextEditingController? get widgetController => widget.controller;

  @override
  FocusNode? get widgetFocusNode => widget.focusNode;

  @override
  void didUpdateWidget(KezinPhoneField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.country != widget.country) {
      final national = oldWidget.country.nationalDigits(controller.text);
      // Not during build: the controller may belong to the caller.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final country = widget.country;
        final text = country.formatNational(national);
        if (text != controller.text) {
          controller.value = TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: text.length),
          );
        }
        widget.onChanged?.call(country.toE164(text));
      });
    }
  }

  String _e164(String text) => widget.country.toE164(text);

  @override
  Widget build(BuildContext context) {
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
    final onChanged = widget.onChanged;
    final onSubmitted = widget.onSubmitted;
    final selectable = widget.showCountrySelector && !availability.isReadOnly;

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
          padding: const EdgeInsets.symmetric(
            horizontal: KezinSpacing.spacing16,
            vertical: KezinSpacing.spacing4,
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              spacing: kezinFieldControlGap,
              children: [
                _CountryButton(
                  country: widget.country,
                  color: style.input,
                  showChevron: selectable,
                  disabled: disabled,
                  onPressed: selectable && availability.isEnabled
                      ? widget.onCountryPressed
                      : null,
                ),
                SizedBox(
                  height: KezinSize.icon,
                  child: VerticalDivider(
                    width: KezinSize.strokeDefault,
                    thickness: KezinSize.strokeDefault,
                    color: context.kezinColors.outlineVariant,
                  ),
                ),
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
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.ltr,
                    autocorrect: false,
                    autofillHints: const [AutofillHints.telephoneNumber],
                    inputFormatters: [KezinPhoneFormatter(widget.country)],
                    textInputAction: widget.textInputAction,
                    autofocus: widget.autofocus,
                    scrollPadding: widget.scrollPadding,
                    onChanged: onChanged == null
                        ? null
                        : (text) => onChanged(_e164(text)),
                    onSubmitted: onSubmitted == null
                        ? null
                        : (text) => onSubmitted(_e164(text)),
                  ),
                ),
                if (success != null) const KezinIcon(KezinIcons.check),
              ],
            ),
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

/// Figma frame `Country`: flag, dial code and chevron, 4 apart, as one
/// button named «Country code» whose value is the dial code.
class _CountryButton extends StatelessWidget {
  const _CountryButton({
    required this.country,
    required this.color,
    required this.showChevron,
    required this.disabled,
    required this.onPressed,
  });

  final KezinCountry country;
  final Color color;
  final bool showChevron;
  final bool disabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = DesignSystemLocalizations.of(context);
    return KezinTouchTarget(
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        label: l10n.phoneCountryCode,
        value: '${country.localizedName(l10n)} ${country.dialCode}',
        excludeSemantics: true,
        onTap: onPressed,
        // A transparent Material above the control fill, so the ink shows.
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            splashFactory: NoSplash.splashFactory,
            borderRadius: KezinShape.radiusSmall,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: KezinSpacing.spacing4,
              children: [
                KezinCountryFlag(
                  country: country,
                  opacity: disabled ? color.a : 1,
                ),
                Text(
                  country.dialCode,
                  style: context.kezinText.bodyLarge?.copyWith(color: color),
                ),
                if (showChevron) const KezinIcon(KezinIcons.expandMore),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
