import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The text field of one line of `KezinModerationActionForm` (the duration,
/// the evidence reference): its texts and its controller.
@immutable
class KezinActionTextInput {
  const KezinActionTextInput({
    required this.label,
    required this.controller,
    this.helperText,
    this.errorText,
    this.maxLength,
    this.digitsOnly = false,
    this.required = false,
  });

  final String label;
  final TextEditingController controller;
  final String? helperText;
  final String? errorText;
  final int? maxLength;

  /// Only digits can be typed (a number of days).
  final bool digitsOnly;

  /// The field has to be filled: its label carries the asterisk.
  final bool required;
}

/// The "also suspend" step of the form (the P19 flow, BRQ-13 AC5): a
/// checkbox that, when ticked, shows the duration of the second action.
@immutable
class KezinActionFollowUp {
  const KezinActionFollowUp({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.duration,
  });

  /// "Also suspend the owner".
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  /// Shown while [value] is true.
  final KezinActionTextInput duration;
}

/// A yes-or-no option of the form, shown as a checkbox after the duration
/// (for example "Suspected minor" on a suspension, BRQ-13 A7).
@immutable
class KezinActionFlag {
  const KezinActionFlag({
    required this.label,
    required this.value,
    required this.onChanged,
    this.helperText,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  /// What ticking the option does, under the checkbox.
  final String? helperText;
}

/// `Product/Desktop/Moderation/ActionForm`: the fields of the dialog in
/// which a moderator applies a moderation action (BRQ-13 S2 steps 1-2): the
/// action type, the rule reference, the reason, then, where the type needs
/// them, the restriction kind, the duration in days and an evidence
/// reference, and a note that states what the action does. The caller owns
/// every value and every validation: this component only lays the fields
/// out, writes the errors the caller gives it and disables itself while
/// [busy]. The caller writes all texts in the interface language.
///
/// A field whose configuration is null is not shown. [typeOptions] with a
/// null [onTypeChanged] shows the chosen type as the only, fixed option (a
/// restore). Built from design-system fields; to be drawn in Figma.
class KezinModerationActionForm<T extends Object> extends StatelessWidget {
  const KezinModerationActionForm({
    required this.typeLabel,
    required this.typeOptions,
    required this.type,
    required this.ruleLabel,
    required this.ruleOptions,
    required this.rule,
    required this.onRuleChanged,
    required this.reasonLabel,
    required this.reasonController,
    this.onTypeChanged,
    this.typePlaceholder,
    this.rulePlaceholder,
    this.ruleRequired = true,
    this.ruleHelperText,
    this.ruleError,
    this.reasonRequired = true,
    this.reasonHelperText,
    this.reasonError,
    this.reasonMaxLength,
    this.restrictionLabel,
    this.restrictionOptions = const [],
    this.restriction,
    this.onRestrictionChanged,
    this.restrictionError,
    this.duration,
    this.evidence,
    this.authorityOrder,
    this.followUp,
    this.flag,
    this.noticeTitle,
    this.notice,
    this.errorTitle,
    this.errorMessage,
    this.busy = false,
    super.key,
  }) : assert(typeLabel != '', 'The type needs a label');

  final String typeLabel;
  final List<KezinSelectOption<T>> typeOptions;
  final T? type;
  final ValueChanged<T?>? onTypeChanged;
  final String? typePlaceholder;

  final String ruleLabel;
  final List<KezinSelectOption<String>> ruleOptions;
  final String? rule;
  final ValueChanged<String?> onRuleChanged;
  final String? rulePlaceholder;
  final bool ruleRequired;
  final String? ruleHelperText;
  final String? ruleError;

  final String reasonLabel;
  final TextEditingController reasonController;
  final bool reasonRequired;
  final String? reasonHelperText;
  final String? reasonError;
  final int? reasonMaxLength;

  /// The restriction kind of a restrict action; hidden when
  /// [restrictionOptions] is empty.
  final String? restrictionLabel;
  final List<KezinSelectOption<String>> restrictionOptions;
  final String? restriction;
  final ValueChanged<String?>? onRestrictionChanged;
  final String? restrictionError;

  /// The duration in days of a restriction or a suspension.
  final KezinActionTextInput? duration;

  /// The evidence reference, for example a screenshot or a document.
  final KezinActionTextInput? evidence;

  /// The reference of an authority order (BRQ-13 A8).
  final KezinActionTextInput? authorityOrder;

  final KezinActionFollowUp? followUp;

  /// A checkbox after the duration; null shows none.
  final KezinActionFlag? flag;

  /// A note under the fields that states what the action does (the 24-hour
  /// cooling period of a ban, what a suspension does).
  final String? noticeTitle;
  final String? notice;

  /// A failure the server reported that no field owns.
  final String? errorTitle;
  final String? errorMessage;

  /// Disables every field while the request runs.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final availability = busy
        ? KezinFieldAvailability.disabled
        : KezinFieldAvailability.enabled;
    final errorMessage = this.errorMessage;
    final notice = this.notice;
    final duration = this.duration;
    final evidence = this.evidence;
    final authorityOrder = this.authorityOrder;
    final followUp = this.followUp;
    final flag = this.flag;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing16,
      children: [
        if (errorMessage != null)
          KezinBanner(
            tone: KezinBannerTone.error,
            title: errorTitle ?? errorMessage,
            message: errorTitle == null ? null : errorMessage,
          ),
        KezinSelectField<T>(
          label: typeLabel,
          options: typeOptions,
          value: type,
          placeholder: typePlaceholder,
          required: true,
          onChanged: busy ? null : onTypeChanged,
          availability: onTypeChanged == null
              ? KezinFieldAvailability.readOnly
              : availability,
        ),
        if (restrictionOptions.isNotEmpty)
          KezinSelectField<String>(
            label: restrictionLabel ?? '',
            options: restrictionOptions,
            value: restriction,
            required: true,
            errorText: restrictionError,
            onChanged: busy ? null : onRestrictionChanged,
            availability: availability,
          ),
        if (duration != null) _TextInput(input: duration, busy: busy),
        if (flag != null)
          KezinCheckbox(
            label: flag.label,
            description: flag.helperText,
            selection: flag.value
                ? KezinCheckboxSelection.checked
                : KezinCheckboxSelection.unchecked,
            onChanged: flag.onChanged,
            availability: availability,
          ),
        KezinSelectField<String>(
          label: ruleLabel,
          options: ruleOptions,
          value: rule,
          placeholder: rulePlaceholder,
          required: ruleRequired,
          helperText: ruleHelperText,
          errorText: ruleError,
          onChanged: busy ? null : onRuleChanged,
          availability: availability,
        ),
        KezinTextArea(
          label: reasonLabel,
          controller: reasonController,
          required: reasonRequired,
          helperText: reasonHelperText,
          errorText: reasonError,
          maxLength: reasonMaxLength,
          availability: availability,
        ),
        if (evidence != null) _TextInput(input: evidence, busy: busy),
        if (authorityOrder != null)
          _TextInput(input: authorityOrder, busy: busy),
        if (followUp != null) ...[
          KezinCheckbox(
            label: followUp.label,
            selection: followUp.value
                ? KezinCheckboxSelection.checked
                : KezinCheckboxSelection.unchecked,
            onChanged: followUp.onChanged,
            availability: availability,
          ),
          if (followUp.value) _TextInput(input: followUp.duration, busy: busy),
        ],
        if (notice != null)
          KezinBanner(
            title: noticeTitle ?? notice,
            message: noticeTitle == null ? null : notice,
          ),
      ],
    );
  }
}

class _TextInput extends StatelessWidget {
  const _TextInput({required this.input, required this.busy});

  final KezinActionTextInput input;
  final bool busy;

  @override
  Widget build(BuildContext context) => KezinTextField(
    label: input.label,
    required: input.required,
    controller: input.controller,
    helperText: input.helperText,
    errorText: input.errorText,
    maxLength: input.maxLength,
    keyboardType: input.digitsOnly ? TextInputType.number : null,
    inputFormatters: input.digitsOnly
        ? [FilteringTextInputFormatter.digitsOnly]
        : null,
    availability: busy
        ? KezinFieldAvailability.disabled
        : KezinFieldAvailability.enabled,
  );
}
