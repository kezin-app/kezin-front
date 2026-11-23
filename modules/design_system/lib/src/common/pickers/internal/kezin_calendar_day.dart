import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_focus.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:material_ui/material_ui.dart';

/// `.Shared/Internal/CalendarDay`: a day of a calendar grid — a pill that
/// fills its cell (at least 44 high), the number in `body/large`.
///
/// Unselected: `On Surface` text, `Surface Container High` when hovered and
/// `Surface Container Highest` when pressed. Selected: `Primary` fill and
/// `On Primary` text. A day [inRange] of a period (between its start and
/// end, which are selected) uses `On Secondary Container` on the period
/// band drawn by the grid. [focused] draws the 2 dp keyboard ring
/// (`Primary`, `On Primary` on a selected day). [today] adds the 3 dp dot
/// 2 under the number. Disabled days are at 38 % and ignore input.
///
/// Screen readers get one button named [semanticLabel] with its selected
/// and enabled state.
class KezinCalendarDay extends StatefulWidget {
  const KezinCalendarDay({
    required this.label,
    required this.semanticLabel,
    required this.onTap,
    this.selected = false,
    this.inRange = false,
    this.today = false,
    this.focused = false,
    this.enabled = true,
    super.key,
  });

  /// Figma `Day`: the number as shown.
  final String label;
  final String semanticLabel;
  final VoidCallback onTap;
  final bool selected;
  final bool inRange;

  /// Figma `Today`.
  final bool today;
  final bool focused;
  final bool enabled;

  @override
  State<KezinCalendarDay> createState() => _KezinCalendarDayState();
}

class _KezinCalendarDayState extends State<KezinCalendarDay> {
  bool _hovered = false;
  bool _pressed = false;

  void _setHovered(bool value) {
    if (_hovered != value) setState(() => _hovered = value);
  }

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final enabled = widget.enabled;
    final selected = widget.selected;
    final fill = selected
        ? scheme.primary
        : enabled && _pressed
        ? scheme.surfaceContainerHighest
        : enabled && _hovered
        ? scheme.surfaceContainerHigh
        : null;
    final textColor = selected
        ? scheme.onPrimary
        : widget.inRange
        ? scheme.onSecondaryContainer
        : scheme.onSurface;
    final ring = selected ? scheme.onPrimary : scheme.primary;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Balances the dot below so the number stays centred.
        const SizedBox(
          height: KezinSize.calendarTodayMarker + KezinSpacing.spacing2,
        ),
        Text(
          widget.label,
          style: context.kezinText.bodyLarge?.copyWith(color: textColor),
        ),
        const SizedBox(height: KezinSpacing.spacing2),
        SizedBox.square(
          dimension: KezinSize.calendarTodayMarker,
          child: widget.today
              ? DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: const CircleBorder(),
                    color: selected ? scheme.onPrimary : scheme.primary,
                  ),
                )
              : null,
        ),
      ],
    );

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: widget.semanticLabel,
      onTap: enabled ? widget.onTap : null,
      excludeSemantics: true,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: (_) => _setHovered(true),
        onExit: (_) => _setHovered(false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? widget.onTap : null,
          onTapDown: enabled ? (_) => _setPressed(true) : null,
          onTapUp: enabled ? (_) => _setPressed(false) : null,
          onTapCancel: enabled ? () => _setPressed(false) : null,
          child: Opacity(
            opacity: enabled ? 1 : KezinState.disabledContent,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: KezinSize.calendarDayHeight,
              ),
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: fill,
                  shape: StadiumBorder(
                    side: widget.focused
                        ? BorderSide(color: ring, width: KezinFocus.width)
                        : BorderSide.none,
                  ),
                ),
                child: Center(child: content),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
