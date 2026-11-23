import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/inputs/internal/kezin_parsed_field.dart';
import 'package:design_system/src/common/inputs/internal/kezin_picker_row.dart';
import 'package:design_system/src/common/inputs/kezin_field_availability.dart';
import 'package:design_system/src/common/inputs/selection/kezin_field_input_mode.dart';
import 'package:design_system/src/common/pickers/internal/kezin_calendar_text.dart';
import 'package:design_system/src/common/pickers/kezin_date_picker.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/DateField` (`Input Mode=Editable`) and `Shared/DateField/Picker`
/// of page `01 — Base · Shared`: one day, as a date-only `DateTime`.
///
/// Picker (the default): the picker row with the calendar icon and the
/// date in the locale's numeric format ("07.11.2026", "11/7/2026"); it
/// opens `KezinDatePicker` (popover from 840 dp, bottom sheet below)
/// with [confirmLabel]; the confirmed day calls [onChanged].
///
/// Editable: `Shared/TextField/Filled/Compact` with the calendar icon;
/// the typed date is read in the locale's numeric format when the field
/// loses focus or on Enter. A text that is not a date, or a day outside
/// [firstDate]…[lastDate] or rejected by [selectableDayPredicate], shows
/// an error (a rejected day its own "not available" message) and keeps
/// the text; an emptied field reports null. The chevron
/// opens the same picker.
class KezinDateField extends StatefulWidget {
  KezinDateField({
    required this.label,
    required this.firstDate,
    required this.lastDate,
    required this.confirmLabel,
    this.value,
    this.onChanged,
    this.inputMode = KezinFieldInputMode.picker,
    this.pickerTitle,
    this.currentDate,
    this.selectableDayPredicate,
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
  }) : assert(label != '', 'A date field needs a label'),
       assert(
         !DateUtils.dateOnly(lastDate).isBefore(DateUtils.dateOnly(firstDate)),
         'lastDate is before firstDate',
       );

  /// Figma `Label`.
  final String label;

  /// The day (its time is ignored); null is Figma `Value=Empty`.
  final DateTime? value;
  final ValueChanged<DateTime?>? onChanged;
  final DateTime firstDate;
  final DateTime lastDate;

  /// Label of the picker's Confirm button.
  final String confirmLabel;

  /// Title of the picker; null hides it.
  final String? pickerTitle;
  final DateTime? currentDate;
  final SelectableDayPredicate? selectableDayPredicate;

  /// Figma `Input Mode`.
  final KezinFieldInputMode inputMode;

  /// Figma `Placeholder`.
  final String? placeholder;

  /// Figma `Helper Text`, `Error Message`, `Success Message` (Editable).
  final String? helperText;
  final String? errorText;
  final String? successText;
  final bool required;

  /// Figma `Availability`.
  final KezinFieldAvailability availability;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool useRootNavigator;

  /// Picker: a clear button after the pill reports null.
  final bool clearable;

  @override
  State<KezinDateField> createState() => _KezinDateFieldState();
}

class _KezinDateFieldState extends State<KezinDateField> {
  bool _open = false;

  bool _inBounds(DateTime day) =>
      !day.isBefore(DateUtils.dateOnly(widget.firstDate)) &&
      !day.isAfter(DateUtils.dateOnly(widget.lastDate));

  bool _allowed(DateTime day) =>
      _inBounds(day) && (widget.selectableDayPredicate?.call(day) ?? true);

  Future<DateTime?> _pick(BuildContext anchor, DateTime? current) {
    final initial = current == null ? null : DateUtils.dateOnly(current);
    return KezinDatePicker.show(
      anchor,
      confirmLabel: widget.confirmLabel,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      title: widget.pickerTitle,
      initialDate: initial != null && _allowed(initial) ? initial : null,
      currentDate: widget.currentDate,
      selectableDayPredicate: widget.selectableDayPredicate,
      useRootNavigator: widget.useRootNavigator,
    );
  }

  Future<void> _openPicker(BuildContext pill) async {
    setState(() => _open = true);
    final picked = await _pick(pill, widget.value);
    if (!mounted) return;
    setState(() => _open = false);
    final value = widget.value;
    // Compared as days: a value with a time is the same day.
    if (picked != null &&
        (value == null || picked != DateUtils.dateOnly(value))) {
      widget.onChanged?.call(picked);
    }
  }

  KezinParseResult<DateTime> _parse(BuildContext context, String text) {
    final calendar = KezinCalendarText.of(context);
    final l10n = DesignSystemLocalizations.of(context);
    final day = calendar.parseNumericDate(text);
    if (day == null) {
      return (
        value: null,
        error: l10n.fieldDateInvalid(
          calendar.numericDate(DateUtils.dateOnly(widget.lastDate)),
        ),
      );
    }
    if (!_inBounds(day)) {
      return (
        value: null,
        error: l10n.fieldDateOutOfRange(
          calendar.numericDate(widget.firstDate),
          calendar.numericDate(widget.lastDate),
        ),
      );
    }
    if (!_allowed(day)) {
      return (value: null, error: l10n.fieldDateUnavailable);
    }
    return (value: day, error: null);
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    if (widget.inputMode == KezinFieldInputMode.editable) {
      return KezinParsedField<DateTime>(
        label: widget.label,
        value: value == null ? null : DateUtils.dateOnly(value),
        format: (context, day) =>
            KezinCalendarText.of(context).numericDate(day),
        parse: _parse,
        openPicker: _pick,
        pickerLabel: DesignSystemLocalizations.of(context).fieldOpenCalendar,
        leadingIcon: KezinIcons.plansOutline,
        onChanged: widget.onChanged,
        placeholder: widget.placeholder,
        helperText: widget.helperText,
        errorText: widget.errorText,
        successText: widget.successText,
        required: widget.required,
        availability: widget.availability,
        keyboardType: TextInputType.datetime,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9./\-]')),
        ],
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
      );
    }
    return KezinPickerRow(
      label: widget.label,
      valueText: value == null
          ? null
          : KezinCalendarText.of(context).numericDate(value),
      placeholder: widget.placeholder,
      leadingIcon: KezinIcons.plansOutline,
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
