import 'package:design_system/src/common/containers/internal/kezin_container_content.dart';
import 'package:design_system/src/common/containers/internal/kezin_finite_width.dart';
import 'package:design_system/src/common/containers/internal/kezin_surface.dart';
import 'package:design_system/src/common/containers/kezin_container.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Size` of `Shared/Card`.
enum KezinCardSize {
  /// Full-width vertical feeds; at least 240 wide where the parent allows.
  regular,

  /// Horizontal carousels and grids of two or more columns; no minimum
  /// width.
  compact,
}

/// `Shared/Card`: a `Shared/Container` that is one tap target.
///
/// The whole card is the only target, so it carries no action of its own.
/// Hovered swaps the fill to `Surface Container High`, pressed to `Surface
/// Container Highest`; keyboard focus draws the 2 dp `Primary` ring inside;
/// Where the width is unbounded (a horizontal list) it is 240 wide.
/// [onTap] null is `Availability=Disabled` (the card at 0.38 opacity, not
/// focusable). Screen readers read the card as one button made of
/// [semanticLabel] (when given) and its texts.
///
/// [title] and [body] are the container's; product cards compose their
/// own content in [body].
class KezinCard extends StatefulWidget {
  const KezinCard({
    required this.onTap,
    this.appearance = KezinContainerAppearance.filled,
    this.size = KezinCardSize.regular,
    this.title,
    this.body,
    this.semanticLabel,
    super.key,
  }) : assert(title != null || body != null, 'A card needs a title or a body');

  final VoidCallback? onTap;
  final KezinContainerAppearance appearance;
  final KezinCardSize size;

  /// Figma `Title`, `title/medium`.
  final String? title;

  /// Figma `Body` slot, drawn in `body/medium`.
  final Widget? body;

  /// Accessible name added before the texts of the card.
  final String? semanticLabel;

  @override
  State<KezinCard> createState() => _KezinCardState();
}

class _KezinCardState extends State<KezinCard> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onTap != null;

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

  @override
  void didUpdateWidget(KezinCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) {
      _hovered = false;
      _pressed = false;
    }
  }

  void _onHighlightMode(FocusHighlightMode mode) {
    if (_focused) setState(() {});
  }

  bool get _showFocusRing =>
      _enabled &&
      _focused &&
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final background = !_enabled
        ? null
        : _pressed
        ? scheme.surfaceContainerHighest
        : _hovered
        ? scheme.surfaceContainerHigh
        : null;
    // No ink: the variants change the fill instead of drawing a layer.
    final noInk = WidgetStatePropertyAll<Color?>(
      scheme.surface.withValues(alpha: 0),
    );

    final card = MergeSemantics(
      child: Semantics(
        button: true,
        enabled: _enabled,
        label: widget.semanticLabel,
        child: KezinSurface(
          appearance: widget.appearance,
          background: background,
          focusRing: _showFocusRing,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: widget.onTap,
              canRequestFocus: _enabled,
              onHover: (value) => setState(() => _hovered = value),
              onHighlightChanged: (value) => setState(() => _pressed = value),
              onFocusChange: (value) => setState(() => _focused = value),
              splashFactory: NoSplash.splashFactory,
              overlayColor: noInk,
              child: KezinContainerContent(
                title: widget.title,
                body: widget.body,
                titleIsHeader: false,
              ),
            ),
          ),
        ),
      ),
    );

    return KezinFiniteWidth(
      fallback: KezinSize.containerMinWidth,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: widget.size == KezinCardSize.regular
              ? KezinSize.containerMinWidth
              : 0,
        ),
        child: _enabled
            ? card
            : Opacity(opacity: KezinState.disabledContent, child: card),
      ),
    );
  }
}
