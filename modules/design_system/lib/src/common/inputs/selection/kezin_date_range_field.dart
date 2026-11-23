import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/inputs/internal/kezin_parsed_field.dart';
import 'package:design_system/src/common/inputs/internal/kezin_picker_row.dart';
import 'package:design_system/src/common/inputs/kezin_field_availability.dart';
import 'package:design_system/src/common/inputs/selection/kezin_field_input_mode.dart';
import 'package:design_system/src/common/pickers/internal/kezin_calendar_text.dart';
import 'package:design_system/src/common/pickers/kezin_date_range_picker.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/DateRangeField` (`Input Mode=Editable`) and
/// `Shared/DateRangeField/Picker` of page `01 — Base · Shared`: a period
/// of whole days as a `DateTimeRange` (start and end dates, both
/// included).
///
/// Picker (the default): the picker row with the calendar icon and the
/// period in the locale's numeric format ("12.11 – 18.11.2026"); it opens
/// `KezinDateRangePicker` (bottom sheet with one month below 840 dp,
/// dialog with two months from 840) with [applyLabel] and [cancelLabel];
/// the applied period calls [onChanged].
///
/// Editable: the period is typed as two numeric dates separated by a dash
/// (the start may leave out its year) and read when the field loses focus
/// or on Enter. A text that is not a period, an end before the start, a
/// day outside [firstDate]…[lastDate] or a day in the period rejected by
/// [selectableDayPredicate] shows an error and keeps the
/// text; an emptied field reports null.
class KezinDateRangeField extends StatefulWidget {
  KezinDateRangeField({
    required this.label,
    required this.firstDate,
    required this.lastDate,
    required this.applyLabel,
    required this.cancelLabel,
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
    this.valueLabel,
    super.key,
  }) : assert(label != '', 'A date range field needs a label'),
       assert(
         !DateUtils.dateOnly(lastDate).isBefore(DateUtils.dateOnly(firstDate)),
         'lastDate is before firstDate',
       );

  /// Figma `Label`.
  final String label;

  /// The period (times ignored); null is Figma `Value=Empty`.
  final DateTimeRange? value;
  final ValueChanged<DateTimeRange?>? onChanged;
  final DateTime firstDate;
  final DateTime lastDate;

  /// Labels of the picker's Apply and Cancel buttons.
  final String applyLabel;
  final String cancelLabel;
  final String? pickerTitle;
  final DateTime? currentDate;
  final SelectableDayPredicate? selectableDayPredicate;

  /// Figma `Input Mode`.
  final KezinFieldInputMode inputMode;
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

  /// Picker: shown in the pill instead of the formatted [value], also when
  /// [value] is null — for a value the field cannot hold, such as an
  /// open-ended filter ("from 12.11.2026"). With [clearable] it can be
  /// cleared.
  final String? valueLabel;

  @override
  State<KezinDateRangeField> createState() => _KezinDateRangeFieldState();
}

class _KezinDateRangeFieldState extends State<KezinDateRangeField> {
  bool _open = false;

  static DateTimeRange _days(DateTimeRange range) => DateTimeRange(
    start: DateUtils.dateOnly(range.start),
    end: DateUtils.dateOnly(range.end),
  );

  bool _inBounds(DateTime day) =>
      !day.isBefore(DateUtils.dateOnly(widget.firstDate)) &&
      !day.isAfter(DateUtils.dateOnly(widget.lastDate));

  Future<DateTimeRange?> _pick(BuildContext anchor, DateTimeRange? current) {
    final initial = current == null ? null : _days(current);
    return KezinDateRangePicker.show(
      anchor,
      applyLabel: widget.applyLabel,
      cancelLabel: widget.cancelLabel,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      title: widget.pickerTitle,
      initialRange:
          initial != null && _inBounds(initial.start) && _inBounds(initial.end)
          ? initial
          : null,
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
    if (picked != null && picked != widget.value) {
      widget.onChanged?.call(picked);
    }
  }

  KezinParseResult<DateTimeRange> _parse(BuildContext context, String text) {
    final calendar = KezinCalendarText.of(context);
    final l10n = DesignSystemLocalizations.of(context);
    final range = calendar.parseNumericRange(text);
    if (range == null) {
      final last = DateUtils.dateOnly(widget.lastDate);
      final sample = DateTimeRange(
        start: DateTime(last.year, last.month),
        end: last,
      );
      return (
        value: null,
        error: l10n.fieldDateRangeInvalid(calendar.numericRange(sample)),
      );
    }
    if (range.end.isBefore(range.start)) {
      return (value: null, error: l10n.fieldDateRangeOrder);
    }
    if (!_inBounds(range.start) || !_inBounds(range.end)) {
      return (
        value: null,
        error: l10n.fieldDateOutOfRange(
          calendar.numericDate(widget.firstDate),
          calendar.numericDate(widget.lastDate),
        ),
      );
    }
    final predicate = widget.selectableDayPredicate;
    if (predicate != null) {
      // As in the picker, a period never contains an unavailable day.
      for (
        var day = range.start;
        !day.isAfter(range.end);
        day = DateUtils.addDaysToDate(day, 1)
      ) {
        if (!predicate(day)) {
          return (value: null, error: l10n.fieldDateUnavailable);
        }
      }
    }
    return (
      value: DateTimeRange(start: range.start, end: range.end),
      error: null,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.inputMode == KezinFieldInputMode.editable) {
      final value = widget.value;
      return KezinParsedField<DateTimeRange>(
        label: widget.label,
        value: value == null ? null : _days(value),
        format: (context, range) =>
            KezinCalendarText.of(context).numericRange(range),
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
          FilteringTextInputFormatter.allow(RegExp(r'[0-9./\-–— ]')),
        ],
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
      );
    }
    final value = widget.value;
    return KezinPickerRow(
      label: widget.label,
      valueText:
          widget.valueLabel ??
          (value == null
              ? null
              : KezinCalendarText.of(context).numericRange(_days(value))),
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
