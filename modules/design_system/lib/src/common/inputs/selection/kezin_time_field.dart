import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/inputs/internal/kezin_pair_mask_formatter.dart';
import 'package:design_system/src/common/inputs/internal/kezin_parsed_field.dart';
import 'package:design_system/src/common/inputs/internal/kezin_picker_row.dart';
import 'package:design_system/src/common/inputs/kezin_field_availability.dart';
import 'package:design_system/src/common/inputs/selection/kezin_field_input_mode.dart';
import 'package:design_system/src/common/pickers/internal/kezin_calendar_text.dart';
import 'package:design_system/src/common/pickers/kezin_time_picker.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/TimeField` (`Input Mode=Editable`) and `Shared/TimeField/Picker`
/// of page `01 — Base · Shared`: a time of day as `TimeOfDay`, shown in
/// 24-hour `HH:mm`.
///
/// Picker (the default): the picker row with the clock icon; it opens
/// `KezinTimePicker` (popover from 840 dp, bottom sheet below) with
/// [confirmLabel], [minuteStep], [quickTimes] and [timezoneLabel]; the
/// confirmed time calls [onChanged].
///
/// Editable: the time is typed ("8:05", "08:05", "0805") and read when the
/// field loses focus or on Enter; a text that is not a time, or whose
/// minutes are not a multiple of [minuteStep], shows an error and keeps
/// the text; an emptied field reports null. The chevron opens the same
/// picker.
///
/// Editable with [masked]: the time is typed as `ЧЧ:ММ` on the numeric
/// keyboard; the mask writes the colon itself, a complete text is read at
/// once and [onCompleted] lets the owner move the focus on. The clock icon
/// at the end opens the picker.
class KezinTimeField extends StatefulWidget {
  const KezinTimeField({
    required this.label,
    required this.confirmLabel,
    this.value,
    this.onChanged,
    this.inputMode = KezinFieldInputMode.picker,
    this.masked = false,
    this.onCompleted,
    this.pickerTitle,
    this.minuteStep = 1,
    this.quickTimes = const [],
    this.timezoneLabel,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.successText,
    this.required = false,
    this.availability = KezinFieldAvailability.enabled,
    this.focusNode,
    this.autofocus = false,
    this.useRootNavigator = false,
    this.clearable = false,
    super.key,
  }) : assert(label != '', 'A time field needs a label'),
       assert(
         !masked || inputMode == KezinFieldInputMode.editable,
         'Only an editable time field is masked',
       );

  /// Figma `Label`.
  final String label;

  /// Null is Figma `Value=Empty`.
  final TimeOfDay? value;
  final ValueChanged<TimeOfDay?>? onChanged;

  /// Label of the picker's Done button.
  final String confirmLabel;
  final String? pickerTitle;
  final int minuteStep;
  final List<TimeOfDay> quickTimes;
  final String? timezoneLabel;

  /// Figma `Input Mode`.
  final KezinFieldInputMode inputMode;

  /// Editable: the time is typed as `ЧЧ:ММ` under a mask.
  final bool masked;

  /// Masked: a complete time was typed.
  final VoidCallback? onCompleted;
  final String? placeholder;
  final String? helperText;
  final String? errorText;
  final String? successText;
  final bool required;
  final KezinFieldAvailability availability;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool useRootNavigator;

  /// Picker: a clear button after the pill reports null.
  final bool clearable;

  @override
  State<KezinTimeField> createState() => _KezinTimeFieldState();
}

class _KezinTimeFieldState extends State<KezinTimeField> {
  /// Sample time of the parse error message.
  static const TimeOfDay _example = TimeOfDay(hour: 18, minute: 30);

  bool _open = false;

  Future<TimeOfDay?> _pick(BuildContext anchor, TimeOfDay? current) =>
      KezinTimePicker.show(
        anchor,
        confirmLabel: widget.confirmLabel,
        title: widget.pickerTitle,
        initialTime: current,
        minuteStep: widget.minuteStep,
        quickTimes: widget.quickTimes,
        timezoneLabel: widget.timezoneLabel,
        useRootNavigator: widget.useRootNavigator,
      );

  Future<void> _openPicker(BuildContext pill) async {
    setState(() => _open = true);
    final picked = await _pick(pill, widget.value);
    if (!mounted) return;
    setState(() => _open = false);
    if (picked != null && picked != widget.value) {
      widget.onChanged?.call(picked);
    }
  }

  KezinParseResult<TimeOfDay> _parse(BuildContext context, String text) {
    final time = KezinCalendarText.parseTime(text);
    if (time == null) {
      return (
        value: null,
        error: DesignSystemLocalizations.of(
          context,
        ).fieldTimeInvalid(KezinCalendarText.time(_example)),
      );
    }
    if (time.minute % widget.minuteStep != 0) {
      // The picker offers only these minutes.
      return (
        value: null,
        error: DesignSystemLocalizations.of(
          context,
        ).fieldTimeStep(widget.minuteStep),
      );
    }
    return (value: time, error: null);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.inputMode == KezinFieldInputMode.editable) {
      final masked = widget.masked;
      return KezinParsedField<TimeOfDay>(
        label: widget.label,
        value: widget.value,
        format: (_, time) => KezinCalendarText.time(time),
        parse: _parse,
        openPicker: _pick,
        pickerLabel: DesignSystemLocalizations.of(context).fieldOpenTimePicker,
        leadingIcon: masked ? null : KezinIcons.clock,
        trailingIcon: masked ? KezinIcons.clock : null,
        completeLength: masked ? KezinPairMaskFormatter.completeLength : null,
        onCompleted: widget.onCompleted,
        onChanged: widget.onChanged,
        placeholder: widget.placeholder,
        helperText: widget.helperText,
        errorText: widget.errorText,
        successText: widget.successText,
        required: widget.required,
        availability: widget.availability,
        keyboardType: masked ? TextInputType.number : TextInputType.datetime,
        inputFormatters: [
          if (masked)
            const KezinPairMaskFormatter(':')
          else
            FilteringTextInputFormatter.allow(RegExp('[0-9:.]')),
        ],
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
      );
    }
    final value = widget.value;
    return KezinPickerRow(
      label: widget.label,
      valueText: value == null ? null : KezinCalendarText.time(value),
      placeholder: widget.placeholder,
      leadingIcon: KezinIcons.clock,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      availability: widget.availability,
      open: _open,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      onOpen: _openPicker,
      onClear: widget.clearable ? () => widget.onChanged?.call(null) : null,
    );
  }
}
