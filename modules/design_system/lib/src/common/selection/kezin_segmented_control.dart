import 'package:design_system/src/common/actions/internal/kezin_action_frame.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_style.dart';
import 'package:design_system/src/common/inputs/internal/kezin_filter_scope.dart';
import 'package:design_system/src/common/selection/kezin_segment.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/SegmentedControl`: a single choice of how content is shown, not
/// navigation between screens.
///
/// The container fills its parent (min 240) on `Surface Container High`
/// with padding 4, gap 4 and Corner/Medium; the 2 to 5 [segments] share
/// the width equally. Items keep the Figma minimum of 80 × 48 while it
/// fits; when it does not (for example 5 segments at 320), equal sharing
/// wins and the labels ellipsize instead of overflowing. A tap, Space or
/// Enter on an unselected segment calls [onChanged] with its index; a
/// repeated tap keeps the selection. The control is one Tab stop (the
/// selected segment); while a segment has focus, the left and right arrows
/// (mirrored in RTL) move focus and selection to the neighbouring enabled
/// segment. Screen readers announce the group with [semanticLabel].
///
/// In a desktop `KezinFilterRow` the segments are 40 high, so the control
/// is 48 like the fields beside it.
class KezinSegmentedControl extends StatefulWidget {
  const KezinSegmentedControl({
    required this.segments,
    required this.selectedIndex,
    required this.onChanged,
    this.enabled = true,
    this.semanticLabel,
    super.key,
  }) : assert(
         segments.length >= 2 && segments.length <= 5,
         'A segmented control has 2 to 5 segments',
       ),
       assert(
         selectedIndex >= 0 && selectedIndex < segments.length,
         'selectedIndex must point to a segment',
       );

  final List<KezinSegment> segments;

  /// Figma `Active`.
  final int selectedIndex;

  final ValueChanged<int> onChanged;

  /// Availability of the whole control.
  final bool enabled;

  /// Accessible name of the group.
  final String? semanticLabel;

  @override
  State<KezinSegmentedControl> createState() => _KezinSegmentedControlState();
}

class _KezinSegmentedControlState extends State<KezinSegmentedControl> {
  final List<FocusNode> _nodes = [];

  @override
  void initState() {
    super.initState();
    _syncNodes();
  }

  @override
  void didUpdateWidget(KezinSegmentedControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncNodes();
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _syncNodes() {
    while (_nodes.length < widget.segments.length) {
      _nodes.add(FocusNode(debugLabel: 'KezinSegment ${_nodes.length}'));
    }
    while (_nodes.length > widget.segments.length) {
      // Still attached to the old item until this frame rebuilds it.
      final node = _nodes.removeLast();
      WidgetsBinding.instance.addPostFrameCallback((_) => node.dispose());
    }
    for (var i = 0; i < _nodes.length; i++) {
      _nodes[i].skipTraversal = i != widget.selectedIndex;
    }
  }

  bool _isEnabled(int index) =>
      widget.enabled && widget.segments[index].enabled;

  void _select(int index) {
    if (index != widget.selectedIndex) widget.onChanged(index);
  }

  /// Selects the next enabled segment in reading order ([step] 1) or the
  /// previous one (-1) from the focused segment.
  void _move(int step) {
    // The shortcuts only fire while one of the segments has focus.
    final focused = _nodes.indexWhere((node) => node.hasFocus);
    if (focused < 0) return;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final delta = rtl ? -step : step;
    for (
      var index = focused + delta;
      index >= 0 && index < widget.segments.length;
      index += delta
    ) {
      if (!_isEnabled(index)) continue;
      _nodes[index].requestFocus();
      _select(index);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final segments = widget.segments;
    assert(
      segments[widget.selectedIndex].enabled,
      'selectedIndex must point to an enabled segment',
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowRight): () => _move(1),
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _move(-1),
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: KezinSize.segmentedControlMinWidth,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: context.kezinColors.surfaceContainerHigh,
              borderRadius: KezinShape.radiusMedium,
            ),
            child: Padding(
              padding: const EdgeInsets.all(KezinSpacing.spacing4),
              child: Row(
                children: [
                  for (var i = 0; i < segments.length; i++) ...[
                    if (i > 0) const SizedBox(width: KezinSpacing.spacing4),
                    Expanded(
                      child: _SegmentItem(
                        segment: segments[i],
                        selected: i == widget.selectedIndex,
                        enabled: _isEnabled(i),
                        focusNode: _nodes[i],
                        onTap: () => _select(i),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// `Shared/SegmentedControl/Item`: min 80 × 48, padding 12 · 8, gap 8,
/// Corner/Small; selected on `Surface Container Lowest` with an
/// `On Secondary Container` label, otherwise `On Surface Variant`.
class _SegmentItem extends StatelessWidget {
  const _SegmentItem({
    required this.segment,
    required this.selected,
    required this.enabled,
    required this.focusNode,
    required this.onTap,
  });

  final KezinSegment segment;
  final bool selected;
  final bool enabled;
  final FocusNode focusNode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final color = selected
        ? scheme.onSecondaryContainer
        : scheme.onSurfaceVariant;
    final content = enabled
        ? color
        : color.withValues(alpha: KezinState.disabledContent);
    final icon = segment.icon;
    final filter = KezinFilterScope.of(context);
    return KezinActionFrame(
      style: KezinActionStyle(
        background: selected ? scheme.surfaceContainerLowest : null,
        content: content,
        stateLayer: scheme.onSurface,
        focusRing: scheme.primary,
      ),
      shape: KezinShape.shapeSmall,
      enabled: enabled,
      onTap: onTap,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      focusNode: focusNode,
      minSize: Size(
        KezinSize.segmentMinWidth,
        filter ? KezinSize.buttonSmall : KezinSize.buttonMedium,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: KezinSpacing.spacing8,
        vertical: filter ? KezinSpacing.spacing8 : KezinSpacing.spacing12,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            KezinIcon(icon),
            const SizedBox(width: KezinSpacing.spacing8),
          ],
          Flexible(
            child: Text(
              segment.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context.kezinText.labelLarge?.copyWith(color: content),
            ),
          ),
        ],
      ),
    );
  }
}
