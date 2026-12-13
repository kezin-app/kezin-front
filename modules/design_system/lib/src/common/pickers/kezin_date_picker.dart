import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_route.dart';
import 'package:design_system/src/common/overlays/kezin_popover_placement.dart';
import 'package:design_system/src/common/pickers/internal/kezin_calendar_dates.dart';
import 'package:design_system/src/common/pickers/internal/kezin_calendar_focus.dart';
import 'package:design_system/src/common/pickers/internal/kezin_calendar_grid.dart';
import 'package:design_system/src/common/pickers/internal/kezin_calendar_navigator.dart';
import 'package:design_system/src/common/pickers/internal/kezin_calendar_text.dart';
import 'package:design_system/src/common/pickers/internal/kezin_month_navigation.dart';
import 'package:design_system/src/common/pickers/internal/kezin_month_swipe.dart';
import 'package:design_system/src/common/pickers/internal/kezin_picker_overlay.dart';
import 'package:design_system/src/common/pickers/internal/kezin_picker_surface.dart';
import 'package:design_system/src/common/pickers/internal/kezin_year_grid.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/DatePicker`: one month to choose a day from, then a Confirm
/// button — padding 16, gap 12: the optional [title] (`title/large`), the
/// month navigation, the weekday row and the grid of
/// `.Shared/Internal/CalendarDay`, the chosen date (`body/medium`
/// `On Surface Variant`) and Confirm (`Button/Primary` Medium, full width).
///
/// Month and weekday names, the first day of the week and the date format
/// follow the locale. Days outside [firstDate]…[lastDate] or rejected by
/// [selectableDayPredicate] are Disabled; [currentDate] (today by default)
/// has the Today dot. Selection and confirmation are separate: a tap (or
/// Enter / Space on the focused day) selects; Confirm, enabled once a day
/// is selected, reports it to [onConfirm]. A year chosen in the years
/// moves the selected day to that year (same day and month, the day
/// clamped to the month's length, then to the bounds). The grid is one
/// tab stop: the
/// arrow keys move a day or a week, Page Up / Page Down a month, Home / End
/// to the ends of the week; a swipe changes the month.
///
/// [framed] draws the Figma surface (`Surface Container Low`,
/// Corner/Extra-large); [KezinDatePicker.show] puts the panel unframed in a
/// bottom sheet or a popover, which give the surface.
class KezinDatePicker extends StatefulWidget {
  KezinDatePicker({
    required this.confirmLabel,
    required this.onConfirm,
    required this.firstDate,
    required this.lastDate,
    this.title,
    this.initialDate,
    this.initialDisplayDate,
    this.currentDate,
    this.selectableDayPredicate,
    this.onChanged,
    this.framed = true,
    this.autofocus = false,
    super.key,
  }) : assert(confirmLabel != '', 'The confirm button needs a label'),
       assert(
         !DateUtils.dateOnly(lastDate).isBefore(DateUtils.dateOnly(firstDate)),
         'lastDate is before firstDate',
       );

  /// Figma `Title`; null hides it.
  final String? title;

  /// Label of the Confirm button ("Готово", "Выбрать").
  final String confirmLabel;

  /// Called with the selected day when Confirm is pressed.
  final ValueChanged<DateTime> onConfirm;

  /// Selected when the picker opens, if it is enabled.
  final DateTime? initialDate;

  /// The month the picker opens on when no day is selected (a date of
  /// birth opens years back); null opens on [currentDate]'s month.
  final DateTime? initialDisplayDate;
  final DateTime firstDate;
  final DateTime lastDate;

  /// Today; defaults to the device date.
  final DateTime? currentDate;

  /// Days for which this returns false are Disabled.
  final SelectableDayPredicate? selectableDayPredicate;

  /// Called when the selected day changes (not for a tap on the selected
  /// day), before Confirm.
  final ValueChanged<DateTime>? onChanged;

  final bool framed;

  /// Gives the grid the keyboard focus when the picker appears; `show`
  /// passes true, inline pickers leave it to the user.
  final bool autofocus;

  /// Opens the picker adaptively and completes with the confirmed day, or
  /// null when it is dismissed: below 840 dp window width in a bottom
  /// sheet, from 840 in a popover beside the widget of [context] (the
  /// field), 392 wide. Focus moves into the picker and returns to the
  /// opener when it closes. As in `KezinBottomSheet.show`, the sheet opens
  /// on the nearest navigator unless [useRootNavigator] (a picker belongs
  /// to the page of its field); the popover always opens on the root
  /// navigator, above everything, like `KezinPopover.show`.
  static Future<DateTime?> show(
    BuildContext context, {
    required String confirmLabel,
    required DateTime firstDate,
    required DateTime lastDate,
    String? title,
    DateTime? initialDate,
    DateTime? initialDisplayDate,
    DateTime? currentDate,
    SelectableDayPredicate? selectableDayPredicate,
    KezinPopoverPlacement placement = KezinPopoverPlacement.bottom,
    bool useRootNavigator = false,
  }) {
    return KezinPickerOverlay.open<DateTime>(
      context,
      useRootNavigator: useRootNavigator,
      placement: placement,
      builder: (overlay) => KezinDatePicker(
        title: title,
        confirmLabel: confirmLabel,
        firstDate: firstDate,
        lastDate: lastDate,
        initialDate: initialDate,
        initialDisplayDate: initialDisplayDate,
        currentDate: currentDate,
        selectableDayPredicate: selectableDayPredicate,
        framed: false,
        autofocus: true,
        onConfirm: (date) => KezinOverlayRoute.close<DateTime>(overlay, date),
      ),
    );
  }

  @override
  State<KezinDatePicker> createState() => _KezinDatePickerState();
}

class _KezinDatePickerState extends State<KezinDatePicker> {
  late KezinCalendarNavigator _navigator;
  DateTime? _selected;
  bool _choosingYear = false;

  /// The year with the keyboard focus while the years are open.
  late int _focusedYear;

  DateTime get _today =>
      KezinCalendarDates.day(widget.currentDate ?? DateTime.now());

  @override
  void initState() {
    super.initState();
    _reset(selectInitial: true);
    _focusedYear = _navigator.month.year;
  }

  @override
  void didUpdateWidget(KezinDatePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    final initialChanged = !KezinCalendarDates.sameDay(
      oldWidget.initialDate,
      widget.initialDate,
    );
    if (initialChanged ||
        !KezinCalendarDates.sameDay(oldWidget.firstDate, widget.firstDate) ||
        !KezinCalendarDates.sameDay(oldWidget.lastDate, widget.lastDate) ||
        !KezinCalendarDates.sameDay(
          oldWidget.currentDate,
          widget.currentDate,
        ) ||
        oldWidget.selectableDayPredicate != widget.selectableDayPredicate) {
      _reset(selectInitial: initialChanged);
    }
  }

  /// Rebuilds the navigator for the current bounds. The selection becomes
  /// the initial date when [selectInitial], otherwise it is kept while it
  /// stays enabled.
  void _reset({required bool selectInitial}) {
    final candidate = selectInitial ? widget.initialDate : _selected;
    _navigator = KezinCalendarNavigator(
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      selectableDayPredicate: widget.selectableDayPredicate,
      initialFocus: candidate ?? widget.initialDisplayDate ?? _today,
    );
    _selected = candidate != null && _navigator.isEnabled(candidate)
        ? KezinCalendarDates.day(candidate)
        : null;
    final selected = _selected;
    if (selected != null) _navigator.focus(selected);
  }

  void _select(DateTime date) {
    if (!_navigator.isEnabled(date)) return;
    if (KezinCalendarDates.sameDay(date, _selected)) return;
    setState(() {
      _selected = date;
      _navigator.focus(date);
    });
    widget.onChanged?.call(date);
  }

  void _showMonth(int delta) => setState(() => _navigator.showMonth(delta));

  void _toggleYears() => setState(() {
    _choosingYear = !_choosingYear;
    _focusedYear = _navigator.month.year;
  });

  /// Shows [year]; a selected day moves along to it, so Confirm never
  /// reports a day of a year the person left.
  void _showYear(int year) {
    final before = _selected;
    setState(() {
      if (before != null) _navigator.focus(before);
      _navigator.showYear(year);
      _choosingYear = false;
      if (before != null) {
        final moved = _navigator.focused;
        _selected = _navigator.isEnabled(moved) ? moved : null;
      }
    });
    final after = _selected;
    if (after != null && !KezinCalendarDates.sameDay(before, after)) {
      widget.onChanged?.call(after);
    }
  }

  void _onActivate() {
    if (_choosingYear) {
      _showYear(_focusedYear);
    } else {
      _select(_navigator.focused);
    }
  }

  bool _onMove(LogicalKeyboardKey key, {required bool shift}) {
    if (_choosingYear) return _onMoveYear(key);
    var handled = false;
    setState(() {
      handled = _navigator.moveFocus(
        key,
        firstDayOfWeekIndex: MaterialLocalizations.of(
          context,
        ).firstDayOfWeekIndex,
        textDirection: Directionality.of(context),
      );
    });
    return handled;
  }

  bool _onMoveYear(LogicalKeyboardKey key) {
    final year = KezinYearGrid.move(
      from: _focusedYear,
      key: key,
      firstYear: widget.firstDate.year,
      lastYear: widget.lastDate.year,
      textDirection: Directionality.of(context),
    );
    if (year == null) return false;
    setState(() => _focusedYear = year);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final title = widget.title;
    final selected = _selected;

    return KezinPickerSurface(
      framed: widget.framed,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing12,
        children: [
          if (title != null)
            Semantics(
              header: true,
              child: Text(
                title,
                style: text.titleLarge?.copyWith(color: scheme.onSurface),
              ),
            ),
          KezinCalendarFocus(
            autofocus: widget.autofocus,
            onMove: _onMove,
            onActivate: _onActivate,
            builder: (context, showRing) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing12,
              children: [
                KezinMonthNavigation(
                  month: _navigator.month,
                  onPrevious: !_choosingYear && _navigator.canShowPrevious
                      ? () => _showMonth(-1)
                      : null,
                  onNext: !_choosingYear && _navigator.canShowNext
                      ? () => _showMonth(1)
                      : null,
                  announcement: KezinCalendarText.of(
                    context,
                  ).month(_navigator.month),
                  onLabelTap: _toggleYears,
                  labelExpanded: _choosingYear,
                ),
                if (_choosingYear)
                  KezinYearGrid(
                    firstYear: widget.firstDate.year,
                    lastYear: widget.lastDate.year,
                    selectedYear: _navigator.month.year,
                    focusedYear: showRing ? _focusedYear : null,
                    scrollToYear: _focusedYear,
                    currentYear: _today.year,
                    onYear: _showYear,
                  )
                else
                  KezinMonthSwipe(
                    onSwipe: _showMonth,
                    child: KezinCalendarGrid(
                      month: _navigator.month,
                      today: _today,
                      start: selected,
                      focused: showRing ? _navigator.focused : null,
                      isEnabled: _navigator.isEnabled,
                      onDayTap: _select,
                      gap: KezinSpacing.spacing12,
                    ),
                  ),
              ],
            ),
          ),
          if (selected != null)
            Semantics(
              liveRegion: true,
              child: Text(
                KezinCalendarText.of(context).date(selected),
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          KezinButton(
            label: widget.confirmLabel,
            onPressed: selected == null
                ? null
                : () => widget.onConfirm(selected),
          ),
        ],
      ),
    );
  }
}
