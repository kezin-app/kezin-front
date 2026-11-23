import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_route.dart';
import 'package:design_system/src/common/pickers/internal/kezin_calendar_dates.dart';
import 'package:design_system/src/common/pickers/internal/kezin_calendar_focus.dart';
import 'package:design_system/src/common/pickers/internal/kezin_calendar_grid.dart';
import 'package:design_system/src/common/pickers/internal/kezin_calendar_navigator.dart';
import 'package:design_system/src/common/pickers/internal/kezin_calendar_text.dart';
import 'package:design_system/src/common/pickers/internal/kezin_month_navigation.dart';
import 'package:design_system/src/common/pickers/internal/kezin_month_swipe.dart';
import 'package:design_system/src/common/pickers/internal/kezin_picker_overlay.dart';
import 'package:design_system/src/common/pickers/internal/kezin_picker_surface.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Layout` of `Shared/DateRangePicker`.
enum KezinDateRangePickerLayout {
  /// Desktop: two months side by side, 24 apart.
  twoMonths,

  /// Mobile: one month; a swipe changes it.
  oneMonth,
}

/// `Shared/DateRangePicker`: a period "from — to" — padding 16, gap 16:
/// the optional [title], the Range Summary (start "—" end, `body/large`),
/// one or two months (navigation, weekdays, grid) and the actions Cancel
/// (`Button/Text`) and Apply (`Button/Primary`), Medium, 8 apart.
///
/// The first tap selects the start, the second the end; a day before the
/// start begins again with a new start; the same day twice is a one-day
/// period. Days between start and end lie on a `Secondary Container` band.
/// Apply is disabled until both ends are chosen and reports the period to
/// [onApply]; Cancel calls [onCancel] (by default it closes the overlay the
/// picker is in). Bounds, disabled days, Today, locale and keyboard are as
/// in `KezinDatePicker`; Shift with an arrow key also moves the end.
///
/// [framed] draws the Figma surface (`Surface Container Low`,
/// Corner/Extra-large, `Elevation/3`).
class KezinDateRangePicker extends StatefulWidget {
  KezinDateRangePicker({
    required this.applyLabel,
    required this.cancelLabel,
    required this.onApply,
    required this.firstDate,
    required this.lastDate,
    this.title,
    this.initialRange,
    this.currentDate,
    this.selectableDayPredicate,
    this.onCancel,
    this.layout = KezinDateRangePickerLayout.oneMonth,
    this.framed = true,
    this.autofocus = false,
    super.key,
  }) : assert(applyLabel != '', 'The apply button needs a label'),
       assert(cancelLabel != '', 'The cancel button needs a label'),
       assert(
         !DateUtils.dateOnly(lastDate).isBefore(DateUtils.dateOnly(firstDate)),
         'lastDate is before firstDate',
       );

  /// Figma `Title`; null is `Show Title=false`.
  final String? title;

  /// Label of Apply ("Применить").
  final String applyLabel;

  /// Label of Cancel ("Отмена").
  final String cancelLabel;
  final ValueChanged<DateTimeRange> onApply;

  /// Null closes the overlay the picker is in.
  final VoidCallback? onCancel;

  /// Selected when the picker opens, if both ends are enabled.
  final DateTimeRange? initialRange;
  final DateTime firstDate;
  final DateTime lastDate;

  /// Today; defaults to the device date.
  final DateTime? currentDate;
  final SelectableDayPredicate? selectableDayPredicate;
  final KezinDateRangePickerLayout layout;
  final bool framed;

  /// Gives the grid the keyboard focus when the picker appears; `show`
  /// passes true, inline pickers leave it to the user.
  final bool autofocus;

  /// Opens the picker adaptively and completes with the applied period, or
  /// null for Cancel or a dismissal: below 840 dp window width in a bottom
  /// sheet with one month, from 840 in a dialog with two months. Focus
  /// returns to the opener when it closes. The sheet opens on the nearest
  /// navigator unless [useRootNavigator] (as `KezinBottomSheet.show`: the
  /// picker belongs to the page of its field); the dialog always opens on
  /// the root navigator so its scrim covers the whole app.
  static Future<DateTimeRange?> show(
    BuildContext context, {
    required String applyLabel,
    required String cancelLabel,
    required DateTime firstDate,
    required DateTime lastDate,
    String? title,
    DateTimeRange? initialRange,
    DateTime? currentDate,
    SelectableDayPredicate? selectableDayPredicate,
    bool useRootNavigator = false,
  }) => KezinPickerOverlay.open<DateTimeRange>(
    context,
    useRootNavigator: useRootNavigator,
    dialogMaxWidth: KezinSize.dateRangePickerTwoMonthsWidth,
    builder: (overlay) {
      final wide = KezinPickerOverlay.isWide(overlay);
      return KezinDateRangePicker(
        title: title,
        applyLabel: applyLabel,
        cancelLabel: cancelLabel,
        firstDate: firstDate,
        lastDate: lastDate,
        initialRange: initialRange,
        currentDate: currentDate,
        selectableDayPredicate: selectableDayPredicate,
        layout: wide
            ? KezinDateRangePickerLayout.twoMonths
            : KezinDateRangePickerLayout.oneMonth,
        // The dialog takes the picker's own surface; the sheet gives one.
        framed: wide,
        autofocus: true,
        onApply: (range) =>
            KezinOverlayRoute.close<DateTimeRange>(overlay, range),
      );
    },
  );

  @override
  State<KezinDateRangePicker> createState() => _KezinDateRangePickerState();
}

class _KezinDateRangePickerState extends State<KezinDateRangePicker> {
  late KezinCalendarNavigator _navigator;
  DateTime? _start;
  DateTime? _end;

  DateTime get _today =>
      KezinCalendarDates.day(widget.currentDate ?? DateTime.now());

  bool get _twoMonths => widget.layout == KezinDateRangePickerLayout.twoMonths;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialRange;
    _reset(initial?.start, initial?.end);
  }

  @override
  void didUpdateWidget(KezinDateRangePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    final initial = widget.initialRange;
    final initialChanged = oldWidget.initialRange != initial;
    if (initialChanged ||
        oldWidget.layout != widget.layout ||
        !KezinCalendarDates.sameDay(oldWidget.firstDate, widget.firstDate) ||
        !KezinCalendarDates.sameDay(oldWidget.lastDate, widget.lastDate) ||
        !KezinCalendarDates.sameDay(
          oldWidget.currentDate,
          widget.currentDate,
        ) ||
        oldWidget.selectableDayPredicate != widget.selectableDayPredicate) {
      initialChanged
          ? _reset(initial?.start, initial?.end)
          : _reset(_start, _end);
    }
  }

  /// Rebuilds the navigator for the current bounds and layout with the
  /// period [start]…[end], kept only while all its days are enabled.
  void _reset(DateTime? start, DateTime? end) {
    _navigator = KezinCalendarNavigator(
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      selectableDayPredicate: widget.selectableDayPredicate,
      initialFocus: start ?? _today,
      monthsShown: _twoMonths ? 2 : 1,
    );
    final startOk = start != null && _navigator.isEnabled(start);
    final endOk =
        startOk &&
        end != null &&
        !end.isBefore(start) &&
        _navigator.allEnabledBetween(start, end);
    _start = startOk ? KezinCalendarDates.day(start) : null;
    _end = endOk ? KezinCalendarDates.day(end) : null;
    if (startOk) _navigator.focus(start);
  }

  /// The first tap is the start; the second the end, unless it is before
  /// the start or a disabled day lies between — then it starts again.
  void _select(DateTime date) {
    if (!_navigator.isEnabled(date)) return;
    final start = _start;
    setState(() {
      if (start == null ||
          _end != null ||
          date.isBefore(start) ||
          !_navigator.allEnabledBetween(start, date)) {
        _start = date;
        _end = null;
      } else {
        _end = date;
      }
      _navigator.focus(date);
    });
  }

  void _showMonth(int delta) => setState(() => _navigator.showMonth(delta));

  bool _onMove(LogicalKeyboardKey key, {required bool shift}) {
    var handled = false;
    setState(() {
      handled = _navigator.moveFocus(
        key,
        firstDayOfWeekIndex: MaterialLocalizations.of(
          context,
        ).firstDayOfWeekIndex,
        textDirection: Directionality.of(context),
      );
      final start = _start;
      final focused = _navigator.focused;
      // Shift extends the period to the focused day; across a disabled
      // day (or before the start) the period starts again there.
      if (handled && shift && start != null) {
        if (!focused.isBefore(start) &&
            _navigator.allEnabledBetween(start, focused)) {
          _end = focused;
        } else {
          _start = focused;
          _end = null;
        }
      }
    });
    return handled;
  }

  void _cancel() {
    final onCancel = widget.onCancel;
    if (onCancel != null) {
      onCancel();
    } else {
      KezinOverlayRoute.close<DateTimeRange>(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final title = widget.title;
    final start = _start;
    final end = _end;
    final months = _twoMonths ? 2 : 1;
    final format = KezinCalendarText.of(context);
    // One live region for the visible months.
    final announcement = [
      for (var index = 0; index < months; index++)
        format.month(KezinCalendarDates.addMonths(_navigator.month, index)),
    ].join(' – ');

    return KezinPickerSurface(
      framed: widget.framed,
      elevated: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing16,
        children: [
          if (title != null)
            Semantics(
              header: true,
              child: Text(
                title,
                style: text.titleLarge?.copyWith(color: scheme.onSurface),
              ),
            ),
          _RangeSummary(start: start, end: end),
          KezinCalendarFocus(
            autofocus: widget.autofocus,
            onMove: _onMove,
            onActivate: () => _select(_navigator.focused),
            builder: (context, showRing) => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: KezinSpacing.spacing24,
              children: [
                for (var index = 0; index < months; index++)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: KezinSpacing.spacing8,
                      children: [
                        KezinMonthNavigation(
                          month: KezinCalendarDates.addMonths(
                            _navigator.month,
                            index,
                          ),
                          onPrevious: _navigator.canShowPrevious
                              ? () => _showMonth(-1)
                              : null,
                          onNext: _navigator.canShowNext
                              ? () => _showMonth(1)
                              : null,
                          // Two Months: back on the first, forward on the
                          // last.
                          showPrevious: index == 0,
                          showNext: index == months - 1,
                          announcement: index == 0 ? announcement : null,
                        ),
                        KezinMonthSwipe(
                          onSwipe: _showMonth,
                          child: KezinCalendarGrid(
                            month: KezinCalendarDates.addMonths(
                              _navigator.month,
                              index,
                            ),
                            today: _today,
                            start: start,
                            end: end,
                            focused: showRing ? _navigator.focused : null,
                            isEnabled: _navigator.isEnabled,
                            onDayTap: _select,
                            gap: KezinSpacing.spacing8,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Wrap(
            spacing: KezinSpacing.spacing8,
            runSpacing: KezinSpacing.spacing8,
            children: [
              KezinButton(
                label: widget.cancelLabel,
                type: KezinButtonType.text,
                expand: false,
                onPressed: _cancel,
              ),
              KezinButton(
                label: widget.applyLabel,
                expand: false,
                onPressed: start == null || end == null
                    ? null
                    : () => widget.onApply(
                        DateTimeRange(start: start, end: end),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// `Range Summary`: "12 ноября — 18 ноября 2026"; the start without its
/// year when both ends share it, "—" for an end not chosen yet.
class _RangeSummary extends StatelessWidget {
  const _RangeSummary({required this.start, required this.end});

  final DateTime? start;
  final DateTime? end;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final style = context.kezinText.bodyLarge;
    final format = KezinCalendarText.of(context);
    final start = this.start;
    final end = this.end;
    const dash = '—';
    final startText = start == null
        ? dash
        : end != null && end.year == start.year
        ? format.dateWithoutYear(start)
        : format.date(start);

    return Semantics(
      liveRegion: true,
      child: Wrap(
        spacing: KezinSpacing.spacing8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(startText, style: style?.copyWith(color: scheme.onSurface)),
          if (start != null) ...[
            Text(dash, style: style?.copyWith(color: scheme.onSurfaceVariant)),
            Text(
              end == null ? dash : format.date(end),
              style: style?.copyWith(color: scheme.onSurface),
            ),
          ],
        ],
      ),
    );
  }
}
