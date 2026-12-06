import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:material_ui/material_ui.dart';

/// Figma frame `Search control` of `Shared/SearchBar`: the
/// `Surface Container` pill (Corner/Full, at least 56 high), the
/// `Hover Layer` and the 2 dp `Primary` focus indicator, around the
/// auto-layout content in [child].
///
/// The hover layer and the focus indicator are painted around the content
/// and never change its layout. A tap on the padding focuses [focusNode];
/// the whole control is one tap region with the text input, so tapping the
/// clear button keeps the keyboard open.
class KezinSearchControl extends StatefulWidget {
  const KezinSearchControl({
    required this.focusNode,
    required this.enabled,
    required this.padding,
    required this.child,
    super.key,
  });

  final FocusNode focusNode;

  /// Figma `Availability=Enabled`; false ignores hover, taps and focus.
  final bool enabled;

  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  State<KezinSearchControl> createState() => _KezinSearchControlState();
}

class _KezinSearchControlState extends State<KezinSearchControl> {
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(KezinSearchControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_onFocus);
      widget.focusNode.addListener(_onFocus);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocus);
    super.dispose();
  }

  void _onFocus() => setState(() {});

  void _setHovered(bool hovered) {
    if (_hovered != hovered) setState(() => _hovered = hovered);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.kezinColors;
    final enabled = widget.enabled;
    final focused = enabled && widget.focusNode.hasFocus;

    return TextFieldTapRegion(
      child: MouseRegion(
        // The padding behaves like the text input it surrounds.
        cursor: enabled ? SystemMouseCursors.text : MouseCursor.defer,
        onEnter: (_) => _setHovered(true),
        onExit: (_) => _setHovered(false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          // Only widens the target: the text field is the one node.
          excludeFromSemantics: true,
          onTap: enabled ? widget.focusNode.requestFocus : null,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: colors.surfaceContainer,
              shape: const RoundedRectangleBorder(
                borderRadius: KezinShape.radiusFull,
              ),
            ),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: enabled && _hovered
                    ? colors.onSurface.withValues(alpha: KezinState.hover)
                    : null,
                shape: const RoundedRectangleBorder(
                  borderRadius: KezinShape.radiusFull,
                ),
              ),
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: focused
                    ? ShapeDecoration(
                        shape: RoundedRectangleBorder(
                          borderRadius: KezinShape.radiusFull,
                          side: context.kezinElevations.focusIndicator.copyWith(
                            color: colors.primary,
                          ),
                        ),
                      )
                    : const BoxDecoration(),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: KezinSize.textFieldMedium,
                  ),
                  child: Padding(padding: widget.padding, child: widget.child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
