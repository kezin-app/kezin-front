import 'package:design_system/gen/l10n/design_system_localizations.dart';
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
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/TextArea`: multiline text entry in the Filled style. The control
/// is at least 128 high with 16 padding and grows with its content; the
/// counter under it follows the text.
class KezinTextArea extends StatefulWidget {
  const KezinTextArea({
    required this.label,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.showCounter = true,
    this.maxLength,
    this.required = false,
    this.availability = KezinFieldAvailability.enabled,
    this.onChanged,
    this.textCapitalization = TextCapitalization.sentences,
    this.autofocus = false,
    super.key,
  }) : assert(label != '', 'A text area needs a persistent label');

  /// Figma `Label`.
  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Figma `Placeholder`.
  final String? placeholder;

  /// Figma `Helper Text`.
  final String? helperText;

  /// Figma `Error Message`; non-null is `Validation=Error`.
  final String? errorText;

  /// Figma `Show Counter`; shown only with a [maxLength].
  final bool showCounter;
  final int? maxLength;
  final bool required;

  /// Figma `Availability`.
  final KezinFieldAvailability availability;
  final ValueChanged<String>? onChanged;
  final TextCapitalization textCapitalization;
  final bool autofocus;

  @override
  State<KezinTextArea> createState() => _KezinTextAreaState();
}

class _KezinTextAreaState extends State<KezinTextArea>
    with KezinFieldOwner<KezinTextArea> {
  @override
  TextEditingController? get widgetController => widget.controller;

  @override
  FocusNode? get widgetFocusNode => widget.focusNode;

  @override
  Widget build(BuildContext context) {
    final availability = widget.availability;
    final disabled = availability.isDisabled;
    final error = widget.errorText;
    final style = KezinFieldStyle.of(
      context.kezinColors,
      context.kezinText,
      appearance: KezinTextFieldAppearance.filled,
      availability: availability,
      error: error != null,
      focused: focusNode.hasFocus,
      multiline: true,
    );
    final message = error ?? widget.helperText;
    final maxLength = widget.maxLength;
    final counter = widget.showCounter && maxLength != null
        ? DesignSystemLocalizations.of(
            context,
          ).fieldCounter(controller.text.characters.length, maxLength)
        : null;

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
          multiline: true,
          minHeight: KezinSize.textAreaMin,
          padding: const EdgeInsets.all(KezinSpacing.spacing16),
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: 1,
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
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              textCapitalization: widget.textCapitalization,
              autofocus: widget.autofocus,
              maxLength: maxLength,
              maxLines: null,
              onChanged: widget.onChanged,
            ),
          ),
        ),
        if (message != null || counter != null)
          KezinFieldSupporting(
            message: message,
            kind: error != null
                ? KezinSupportingKind.error
                : KezinSupportingKind.helper,
            disabled: disabled,
            counter: counter,
          ),
      ],
    );
  }
}
