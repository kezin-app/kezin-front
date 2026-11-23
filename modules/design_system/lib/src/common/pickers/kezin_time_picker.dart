import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_route.dart';
import 'package:design_system/src/common/overlays/kezin_popover_placement.dart';
import 'package:design_system/src/common/pickers/internal/kezin_picker_overlay.dart';
import 'package:design_system/src/common/pickers/internal/kezin_picker_surface.dart';
import 'package:design_system/src/common/pickers/internal/kezin_time_wheel.dart';
import 'package:design_system/src/common/selection/kezin_filter_chip.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/TimePicker` (wheel, Figma 11.11.2026): a 24-hour time —
/// padding 16, gap 24: the optional [title], the wheel (hours ":" minutes,
/// the chosen values in `display/medium` on a `Surface Container High`
/// band, one neighbour above and below at 50 %), the optional quick-time
/// chips (`Chip/Filter`, 8 apart), the optional [timezoneLabel]
/// (`body/small` `On Surface Variant`, centred) and Done (`Button/Primary`
/// Medium, full width).
///
/// Hours and minutes are two adjustable controls ("Hours", "Minutes" for
/// screen readers): Arrow Up / Down, a drag, the mouse wheel or a tap on a
/// neighbour moves one step and wraps. Minutes move by [minuteStep]. A
/// chip of [quickTimes] sets both; the chip of the current time shows
/// Selected. Done reports the time to [onConfirm].
///
/// [framed] draws the Figma surface; [KezinTimePicker.show] puts the
/// panel unframed in a bottom sheet or a popover.
class KezinTimePicker extends StatefulWidget {
  KezinTimePicker({
    required this.confirmLabel,
    required this.onConfirm,
    this.title,
    this.initialTime,
    this.minuteStep = 1,
    this.quickTimes = const [],
    this.timezoneLabel,
    this.onChanged,
    this.framed = true,
    this.autofocus = false,
    super.key,
  }) : assert(confirmLabel != '', 'The confirm button needs a label'),
       assert(
         minuteStep > 0 && minuteStep < 60 && 60 % minuteStep == 0,
         'minuteStep divides an hour',
       ),
       assert(
         quickTimes.every((time) => time.minute % minuteStep == 0),
         'Quick times fit minuteStep',
       );

  /// Figma `Title`; null hides it.
  final String? title;

  /// Label of Done ("Готово").
  final String confirmLabel;
  final ValueChanged<TimeOfDay> onConfirm;

  /// Shown when the picker opens (minutes rounded down to [minuteStep]);
  /// defaults to the device time.
  final TimeOfDay? initialTime;

  /// Minutes between two wheel values; divides 60.
  final int minuteStep;

  /// Figma quick-time chips; empty is `Show Quick Times=false`. Their
  /// minutes fit [minuteStep] (in release a chip off the step is snapped
  /// down to it).
  final List<TimeOfDay> quickTimes;

  /// Figma `Timezone Label` ("Время Алматы"); null hides it.
  final String? timezoneLabel;

  /// Called on every change, before Done.
  final ValueChanged<TimeOfDay>? onChanged;

  final bool framed;

  /// Gives the hours wheel the keyboard focus when the picker appears;
  /// `show` passes true, inline pickers leave it to the user.
  final bool autofocus;

  /// Opens the picker adaptively and completes with the confirmed time, or
  /// null when dismissed: below 840 dp window width in a bottom sheet, from
  /// 840 in a popover beside the widget of [context], 320 wide. Focus
  /// returns to the opener when it closes. The sheet opens on the nearest
  /// navigator unless [useRootNavigator] (as `KezinBottomSheet.show`); the
  /// popover always opens on the root navigator (as `KezinPopover.show`).
  static Future<TimeOfDay?> show(
    BuildContext context, {
    required String confirmLabel,
    String? title,
    TimeOfDay? initialTime,
    int minuteStep = 1,
    List<TimeOfDay> quickTimes = const [],
    String? timezoneLabel,
    KezinPopoverPlacement placement = KezinPopoverPlacement.bottom,
    bool useRootNavigator = false,
  }) => KezinPickerOverlay.open<TimeOfDay>(
    context,
    useRootNavigator: useRootNavigator,
    popoverWidth: KezinSize.timePickerWidth,
    placement: placement,
    builder: (overlay) => KezinTimePicker(
      title: title,
      confirmLabel: confirmLabel,
      initialTime: initialTime,
      minuteStep: minuteStep,
      quickTimes: quickTimes,
      timezoneLabel: timezoneLabel,
      framed: false,
      autofocus: true,
      onConfirm: (time) => KezinOverlayRoute.close<TimeOfDay>(overlay, time),
    ),
  );

  @override
  State<KezinTimePicker> createState() => _KezinTimePickerState();
}

class _KezinTimePickerState extends State<KezinTimePicker> {
  static const int _hoursPerDay = TimeOfDay.hoursPerDay;
  static const int _minutesPerHour = TimeOfDay.minutesPerHour;

  static final List<int> _hours = [for (var h = 0; h < _hoursPerDay; h++) h];
  late List<int> _minutes;
  late TimeOfDay _time;

  @override
  void initState() {
    super.initState();
    _minutes = _minutesFor(widget.minuteStep);
    _time = _snapped(widget.initialTime ?? TimeOfDay.now());
  }

  @override
  void didUpdateWidget(KezinTimePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.minuteStep != widget.minuteStep) {
      _minutes = _minutesFor(widget.minuteStep);
      _time = _snapped(_time);
    }
    final initial = widget.initialTime;
    if (initial != null && initial != oldWidget.initialTime) {
      _time = _snapped(initial);
    }
  }

  static List<int> _minutesFor(int step) => [
    for (var m = 0; m < _minutesPerHour; m += step) m,
  ];

  /// [time] with its minutes rounded down to the step.
  TimeOfDay _snapped(TimeOfDay time) => time.replacing(
    minute: time.minute - time.minute % widget.minuteStep,
  );

  void _set(TimeOfDay value) {
    final time = _snapped(value);
    if (time == _time) return;
    setState(() => _time = time);
    widget.onChanged?.call(time);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final l10n = context.designL10n;
    final title = widget.title;
    final timezone = widget.timezoneLabel;
    final quickTimes = widget.quickTimes;

    return KezinPickerSurface(
      framed: widget.framed,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing24,
        children: [
          if (title != null)
            Semantics(
              header: true,
              child: Text(
                title,
                style: text.titleLarge?.copyWith(color: scheme.onSurface),
              ),
            ),
          // Very large text scales the wheel down instead of overflowing.
          LayoutBuilder(
            builder: (context, constraints) => FittedBox(
              fit: BoxFit.scaleDown,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Positioned.fill(child: _WheelBand()),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: KezinSpacing.spacing24,
                      children: [
                        KezinTimeWheel(
                          label: l10n.timePickerHours,
                          autofocus: widget.autofocus,
                          values: _hours,
                          index: _time.hour,
                          onChanged: (index) =>
                              _set(_time.replacing(hour: _hours[index])),
                        ),
                        ExcludeSemantics(
                          child: Text(
                            ':',
                            style: text.displayMedium?.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        KezinTimeWheel(
                          label: l10n.timePickerMinutes,
                          values: _minutes,
                          // The time is always on the step.
                          index: _time.minute ~/ widget.minuteStep,
                          onChanged: (index) =>
                              _set(_time.replacing(minute: _minutes[index])),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (quickTimes.isNotEmpty)
            Wrap(
              alignment: WrapAlignment.center,
              spacing: KezinSpacing.spacing8,
              runSpacing: KezinSpacing.spacing8,
              children: [
                for (final time in quickTimes)
                  KezinFilterChip(
                    label: MaterialLocalizations.of(
                      context,
                    ).formatTimeOfDay(time, alwaysUse24HourFormat: true),
                    selected: _snapped(time) == _time,
                    onSelected: (_) => _set(time),
                  ),
              ],
            ),
          if (timezone != null)
            Text(
              timezone,
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          KezinButton(
            label: widget.confirmLabel,
            onPressed: () => widget.onConfirm(_time),
          ),
        ],
      ),
    );
  }
}

/// `Selection band`: the full-width `Surface Container High` strip
/// (Corner/Large) behind the chosen values, sized by invisible copies of
/// the wheel rows so it follows the text scale.
class _WheelBand extends StatelessWidget {
  const _WheelBand();

  @override
  Widget build(BuildContext context) {
    final text = context.kezinText;
    const sample = '00';
    return ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing8,
        children: [
          Visibility.maintain(
            visible: false,
            child: Text(sample, style: text.headlineSmall),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: context.kezinColors.surfaceContainerHigh,
              borderRadius: KezinShape.radiusLarge,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: KezinSpacing.spacing8,
              ),
              child: Visibility.maintain(
                visible: false,
                child: Text(sample, style: text.displayMedium),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
