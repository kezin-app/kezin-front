import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_focus.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Opacity of the neighbour values of the time wheel (Figma 50 %).
const double kezinTimeWheelNeighbourOpacity = 0.5;

/// One column of the `Shared/TimePicker` wheel (hours or minutes): the
/// value before, the chosen value (`display/medium` `On Surface`, 8 above
/// and below) and the value after (`headline/small` `On Surface Variant`
/// at 50 %), 8 apart. The band behind the chosen value belongs to the
/// picker.
///
/// It is one adjustable control named [label]: semantics increase /
/// decrease, Arrow Up / Arrow Down, a vertical drag (one step per neighbour
/// row), the mouse wheel and a tap on a neighbour move it by one of
/// [values], wrapping at the ends. Every "down" input (Arrow Down, a
/// drag down, the wheel scrolled down, a tap on the value above) goes to
/// the previous value; every "up" input to the next. The keyboard focus
/// ring (2 dp `Primary`, Corner/Large) surrounds the chosen value.
class KezinTimeWheel extends StatefulWidget {
  const KezinTimeWheel({
    required this.label,
    required this.values,
    required this.index,
    required this.onChanged,
    this.autofocus = false,
    super.key,
  }) : assert(values.length > 0, 'A wheel needs values');

  final String label;
  final List<int> values;
  final int index;
  final ValueChanged<int> onChanged;
  final bool autofocus;

  /// Two digits, as the wheel and the quick times show them.
  static String format(int value) => value.toString().padLeft(2, '0');

  @override
  State<KezinTimeWheel> createState() => _KezinTimeWheelState();
}

class _KezinTimeWheelState extends State<KezinTimeWheel> {
  final FocusNode _node = FocusNode(debugLabel: 'KezinTimeWheel');
  double _drag = 0;

  @override
  void initState() {
    super.initState();
    _node.addListener(_rebuild);
    FocusManager.instance.addHighlightModeListener(_highlightChanged);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_highlightChanged);
    _node
      ..removeListener(_rebuild)
      ..dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  void _highlightChanged(FocusHighlightMode _) => setState(() {});

  int _wrapped(int delta) => (widget.index + delta) % widget.values.length;

  void _step(int delta) => widget.onChanged(_wrapped(delta));

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final delta = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp => 1,
      LogicalKeyboardKey.arrowDown => -1,
      _ => 0,
    };
    if (delta == 0) return KeyEventResult.ignored;
    _step(delta);
    return KeyEventResult.handled;
  }

  void _onDrag(DragUpdateDetails details, double rowExtent) {
    _drag += details.primaryDelta ?? 0;
    // Dragging up brings the next value into the band.
    while (_drag <= -rowExtent) {
      _drag += rowExtent;
      _step(1);
    }
    while (_drag >= rowExtent) {
      _drag -= rowExtent;
      _step(-1);
    }
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || event.scrollDelta.dy == 0) return;
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      // Down (a positive delta) goes to the previous value, like Arrow
      // Down and a drag down.
      (resolved) => _step(
        (resolved as PointerScrollEvent).scrollDelta.dy > 0 ? -1 : 1,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final values = widget.values;
    String at(int delta) => KezinTimeWheel.format(values[_wrapped(delta)]);
    final neighbour = text.headlineSmall?.copyWith(
      color: scheme.onSurfaceVariant.withValues(
        alpha: kezinTimeWheelNeighbourOpacity,
      ),
    );
    final ring =
        _node.hasFocus &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    // One neighbour row and its gap: the drag distance of one step.
    final rowExtent =
        MediaQuery.textScalerOf(context).scale(neighbour?.fontSize ?? 0) *
            (neighbour?.height ?? 1) +
        KezinSpacing.spacing8;

    return Semantics(
      label: widget.label,
      value: at(0),
      increasedValue: at(1),
      decreasedValue: at(-1),
      onIncrease: () => _step(1),
      onDecrease: () => _step(-1),
      excludeSemantics: true,
      child: Focus(
        focusNode: _node,
        autofocus: widget.autofocus,
        onKeyEvent: _onKey,
        child: Listener(
          onPointerSignal: _onPointerSignal,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _node.requestFocus,
            onVerticalDragStart: (_) => _drag = 0,
            onVerticalDragUpdate: (details) => _onDrag(details, rowExtent),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: KezinSpacing.spacing8,
              children: [
                GestureDetector(
                  onTap: () => _step(-1),
                  child: Text(at(-1), style: neighbour),
                ),
                DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: RoundedRectangleBorder(
                      borderRadius: KezinShape.radiusLarge,
                      side: ring
                          ? BorderSide(
                              color: scheme.primary,
                              width: KezinFocus.width,
                            )
                          : BorderSide.none,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: KezinSpacing.spacing8,
                    ),
                    child: Text(
                      at(0),
                      style: text.displayMedium?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => _step(1),
                  child: Text(at(1), style: neighbour),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
