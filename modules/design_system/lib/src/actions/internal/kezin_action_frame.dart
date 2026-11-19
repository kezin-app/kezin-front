import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/actions/internal/kezin_action_style.dart';
import 'package:design_system/src/actions/internal/kezin_touch_target.dart';
import 'package:design_system/src/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/tokens/kezin_size.dart';
import 'package:design_system/src/tokens/kezin_state.dart';
import 'package:material_ui/material_ui.dart';

/// The layers every Kezin action shares: `Background` and stroke, `State
/// Layer`, `Focus Ring` and `Touch Target`, around the auto-layout content
/// in [child].
///
/// The background, the state layer and the focus ring are painted around
/// the content and never change its layout. The ring shows only while the
/// action has keyboard focus. [busy] keeps the action enabled in semantics
/// but ignores taps, and announces the design-system "loading" value.
class KezinActionFrame extends StatefulWidget {
  const KezinActionFrame({
    required this.style,
    required this.shape,
    required this.enabled,
    required this.onTap,
    required this.child,
    this.minSize = Size.zero,
    this.padding = EdgeInsets.zero,
    this.busy = false,
    this.semanticLabel,
    this.isLink = false,
    this.toggled,
    this.expanded,
    this.selected,
    this.inMutuallyExclusiveGroup = false,
    this.focusNode,
    this.touchTarget = const Size.square(KezinSize.touchTargetMobile),
    this.statesController,
    super.key,
  });

  final KezinActionStyle style;
  final OutlinedBorder shape;

  /// Figma `Availability`: false draws nothing interactive.
  final bool enabled;

  final VoidCallback? onTap;

  /// Figma min width and min height of the auto-layout frame.
  final Size minSize;

  /// Figma auto-layout padding.
  final EdgeInsets padding;

  /// Figma `Loading` / `Async=Loading`.
  final bool busy;

  /// Accessible name when the content has no text, for example an icon.
  /// The tap and focus semantics of the action stay exposed.
  final String? semanticLabel;

  final bool isLink;
  final bool? toggled;
  final bool? expanded;

  /// Selected state of a chip or a segment, announced by screen readers.
  final bool? selected;

  /// Whether the action is one choice of a group that keeps one selection.
  final bool inMutuallyExclusiveGroup;

  /// Lets a group move keyboard focus between its actions.
  final FocusNode? focusNode;

  /// Minimum hit area around the action; [Size.zero] when a parent
  /// provides it instead.
  final Size touchTarget;

  /// Lets a component restyle itself from the runtime interaction states.
  final WidgetStatesController? statesController;

  final Widget child;

  @override
  State<KezinActionFrame> createState() => _KezinActionFrameState();
}

class _KezinActionFrameState extends State<KezinActionFrame> {
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightMode);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightMode);
    super.dispose();
  }

  void _onHighlightMode(FocusHighlightMode mode) {
    if (_focused) setState(() {});
  }

  void _onFocusChange(bool focused) => setState(() => _focused = focused);

  bool get _showFocusRing =>
      _focused &&
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final interactive = widget.enabled && !widget.busy;
    final loading = widget.busy
        ? Localizations.of<DesignSystemLocalizations>(
            context,
            DesignSystemLocalizations,
          )?.actionLoading
        : null;
    final label = widget.semanticLabel;

    return KezinTouchTarget(
      minSize: widget.touchTarget,
      child: Semantics(
        container: true,
        button: !widget.isLink,
        link: widget.isLink,
        enabled: widget.enabled,
        toggled: widget.toggled,
        expanded: widget.expanded,
        selected: widget.selected,
        inMutuallyExclusiveGroup: widget.inMutuallyExclusiveGroup,
        label: label,
        value: loading,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: style.background,
            shape: widget.shape.copyWith(side: style.border ?? BorderSide.none),
            shadows: style.shadows,
          ),
          child: DecoratedBox(
            decoration: _showFocusRing
                ? ShapeDecoration(
                    shape: widget.shape.copyWith(
                      side: context.kezinElevations.focusIndicator.copyWith(
                        color: style.focusRing,
                      ),
                    ),
                  )
                : const BoxDecoration(),
            position: DecorationPosition.foreground,
            child: Material(
              type: MaterialType.transparency,
              shape: widget.shape,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: interactive ? widget.onTap : null,
                focusNode: widget.focusNode,
                onFocusChange: _onFocusChange,
                canRequestFocus: widget.enabled,
                statesController: widget.statesController,
                customBorder: widget.shape,
                splashFactory: NoSplash.splashFactory,
                overlayColor: _StateLayer(style.stateLayer),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: widget.minSize.width,
                    minHeight: widget.minSize.height,
                  ),
                  child: Padding(
                    padding: widget.padding,
                    child: IconTheme.merge(
                      data: IconThemeData(color: style.content),
                      child: DefaultTextStyle.merge(
                        style: TextStyle(color: style.content),
                        child: widget.child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma `State Layer`: [color] at the `KezinState` opacity of the
/// interaction.
class _StateLayer extends WidgetStateProperty<Color?> {
  _StateLayer(this.color);

  final Color color;

  @override
  Color? resolve(Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) return null;
    if (states.contains(WidgetState.pressed)) {
      return color.withValues(alpha: KezinState.pressed);
    }
    if (states.contains(WidgetState.focused)) {
      return color.withValues(alpha: KezinState.focus);
    }
    if (states.contains(WidgetState.hovered)) {
      return color.withValues(alpha: KezinState.hover);
    }
    return null;
  }
}
