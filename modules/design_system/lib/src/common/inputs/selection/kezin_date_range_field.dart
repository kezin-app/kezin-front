import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/inputs/internal/kezin_digit_mask_formatter.dart';
import 'package:design_system/src/common/inputs/internal/kezin_parsed_field.dart';
import 'package:design_system/src/common/inputs/kezin_field_availability.dart';
import 'package:design_system/src/common/pickers/internal/kezin_calendar_text.dart';
import 'package:design_system/src/common/pickers/kezin_date_range_picker.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/DateRangeField` of page `01 — Base · Shared`: a period of whole
/// days as a `DateTimeRange` (start and end dates, both included). The
/// only period field of the apps.
///
/// `Shared/TextField/Filled/Compact` with the calendar icon at the end:
/// the period is typed as `ДД.ММ.ГГГГ – ДД.ММ.ГГГГ` on the numeric
/// keyboard, the mask writes the points and the dash itself. A complete
/// period is reported at once through [onChanged]. A text that is not a
/// period, an end before the start, a day outside [firstDate]…[lastDate]
/// or a day in the period rejected by [selectableDayPredicate] shows an
/// error and keeps the text; it, an unfinished text and an emptied field
/// report null. The calendar icon opens `KezinDateRangePicker` (bottom
/// sheet with one month below 840 dp, dialog with two months from 840)
/// with [applyLabel] and [cancelLabel].
class KezinDateRangeField extends StatefulWidget {
  KezinDateRangeField({
    required this.label,
    required this.firstDate,
    required this.lastDate,
    required this.applyLabel,
    required this.cancelLabel,
    this.value,
    this.onChanged,
    this.pickerTitle,
    this.currentDate,
    this.selectableDayPredicate,
    this.helperText,
    this.errorText,
    this.successText,
    this.required = false,
    this.availability = KezinFieldAvailability.enabled,
    this.focusNode,
    this.autofocus = false,
    this.useRootNavigator = false,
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
  final String? helperText;
  final String? errorText;
  final String? successText;
  final bool required;
  final KezinFieldAvailability availability;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool useRootNavigator;

  @override
  State<KezinDateRangeField> createState() => _KezinDateRangeFieldState();
}

class _KezinDateRangeFieldState extends State<KezinDateRangeField> {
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

  KezinParseResult<DateTimeRange> _parse(BuildContext context, String text) {
    final l10n = DesignSystemLocalizations.of(context);
    final range = KezinCalendarText.parseNumericRange(text);
    if (range == null) {
      final last = DateUtils.dateOnly(widget.lastDate);
      final sample = DateTimeRange(
        start: DateTime(last.year, last.month),
        end: last,
      );
      return (
        value: null,
        error: l10n.fieldDateRangeInvalid(
          KezinCalendarText.numericRange(sample),
        ),
      );
    }
    if (range.end.isBefore(range.start)) {
      return (value: null, error: l10n.fieldDateRangeOrder);
    }
    if (!_inBounds(range.start) || !_inBounds(range.end)) {
      return (
        value: null,
        error: l10n.fieldDateOutOfRange(
          KezinCalendarText.numericDate(widget.firstDate),
          KezinCalendarText.numericDate(widget.lastDate),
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
    final value = widget.value;
    final l10n = DesignSystemLocalizations.of(context);
    return KezinParsedField<DateTimeRange>(
      label: widget.label,
      value: value == null ? null : _days(value),
      format: KezinCalendarText.numericRange,
      parse: _parse,
      openPicker: _pick,
      pickerLabel: l10n.fieldOpenCalendar,
      trailingIcon: KezinIcons.plansOutline,
      mask: KezinDigitMaskFormatter.dateRange,
      placeholder:
          '${l10n.fieldDatePlaceholder}${KezinCalendarText.rangeSeparator}'
          '${l10n.fieldDatePlaceholder}',
      onChanged: widget.onChanged,
      helperText: widget.helperText,
      errorText: widget.errorText,
      successText: widget.successText,
      required: widget.required,
      availability: widget.availability,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
    );
  }
}
