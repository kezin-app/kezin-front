import 'package:design_system/src/common/overlays/internal/kezin_general_route.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_header.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_inherit.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_motion.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_route.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_scope.dart';
import 'package:design_system/src/common/overlays/internal/kezin_popover_arrow_painter.dart';
import 'package:design_system/src/common/overlays/internal/kezin_popover_layout.dart';
import 'package:design_system/src/common/overlays/kezin_popover_placement.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Popover`: a non-modal surface beside its anchor —
/// `Surface Container Low`, 1 dp `Outline Variant`, `Elevation/2`,
/// Corner/Large, padding 16, gap 12, an optional header (title and close)
/// and the content, which scrolls when the window is short.
///
/// This widget is the surface; [KezinPopover.show] opens it anchored to a
/// widget with the optional 16 × 8 pointer. [padded] false drops the
/// padding for content that brings its own (Figma: menus and pickers in a
/// popover use padding 0, no header, no arrow).
class KezinPopover extends StatelessWidget {
  const KezinPopover({
    required this.child,
    this.title,
    this.onClose,
    this.padded = true,
    super.key,
  });

  /// Figma `Content`.
  final Widget child;

  /// Figma `Title`; null is `Show Header=false`.
  final String? title;

  /// The header's close button; null hides it.
  final VoidCallback? onClose;

  final bool padded;

  /// Opens a popover beside the widget of [anchorContext] and completes
  /// with the value it is closed with (null for a tap outside or Escape).
  ///
  /// The popover opens on the [placement] side and flips when the window
  /// has no room there; it stays 8 dp inside the safe area. Focus moves
  /// into the popover and returns to the anchor when it closes. A title
  /// adds a header with a close button. [alignEnd] lines the popover's end
  /// edge up with the anchor's (Figma: the list of a picker row) instead
  /// of centring it, above or below the anchor.
  static Future<T?> show<T>(
    BuildContext anchorContext, {
    required WidgetBuilder builder,
    String? title,
    KezinPopoverPlacement placement = KezinPopoverPlacement.bottom,
    bool showArrow = true,
    bool padded = true,
    bool alignEnd = false,
  }) {
    final navigator = Navigator.of(anchorContext, rootNavigator: true);
    final anchor = _anchorRect(anchorContext, navigator);
    // General dialogs do not carry the opener's theme like showDialog does.
    final themes = InheritedTheme.capture(
      from: anchorContext,
      to: navigator.context,
    );
    return navigator.push<T>(
      KezinGeneralRoute<T>(
        barrierLabel: MaterialLocalizations.of(
          anchorContext,
        ).modalBarrierDismissLabel,
        barrierColor: anchorContext.kezinColors.scrim.withValues(alpha: 0),
        transitionDuration: KezinOverlayMotion.duration(anchorContext),
        exitDuration: KezinOverlayMotion.exitDuration(
          anchorContext,
        ),
        transitionBuilder: (context, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
        pageBuilder: (context, _, _) => KezinOverlayInherit(
          opener: anchorContext,
          themes: themes,
          child: _AnchoredPopover(
            anchorContext: anchorContext,
            navigator: navigator,
            fallbackAnchor: anchor,
            placement: placement,
            showArrow: showArrow,
            alignEnd: alignEnd,
            // Built under the route's overlay scope, so close finds it.
            popover: Builder(
              builder: (scoped) => KezinPopover(
                title: title,
                onClose: title == null
                    ? null
                    : () => KezinOverlayRoute.close<T>(scoped),
                padded: padded,
                child: Builder(builder: builder),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The anchor's box in the coordinates of the navigator's overlay; the
  /// centre of the overlay when the anchor has no size.
  static Rect? _anchorRect(BuildContext context, NavigatorState navigator) {
    final overlay = navigator.overlay?.context.findRenderObject();
    final box = context.findRenderObject();
    if (overlay is! RenderBox || box is! RenderBox || !box.hasSize) {
      return null;
    }
    return MatrixUtils.transformRect(
      box.getTransformTo(overlay),
      Offset.zero & box.size,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final title = this.title;
    final content = Flexible(child: SingleChildScrollView(child: child));

    return KezinOverlayClaim(
      child: Semantics(
        scopesRoute: true,
        namesRoute: title != null,
        explicitChildNodes: true,
        label: title,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: padded
                ? KezinSize.popoverMaxWidth
                : KezinSize.menuMaxWidth,
          ),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: scheme.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: KezinShape.radiusLarge,
                side: BorderSide(color: scheme.outlineVariant),
              ),
              shadows: context.kezinElevations.level2,
            ),
            child: Material(
              type: MaterialType.transparency,
              shape: KezinShape.shapeLarge,
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: EdgeInsets.all(
                  padded ? KezinSpacing.spacing16 : KezinSpacing.spacing0,
                ),
                // Hugs the content up to the maximum width.
                child: IntrinsicWidth(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: KezinSpacing.spacing12,
                    children: [
                      if (title != null)
                        KezinOverlayHeader(
                          title: title,
                          style: context.kezinText.titleMedium?.copyWith(
                            color: scheme.onSurface,
                          ),
                          gap: KezinSpacing.spacing8,
                          onClose: onClose,
                        ),
                      content,
                    ],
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

/// The popover route's page: the surface and its pointer placed beside
/// the anchor within the safe area.
class _AnchoredPopover extends StatefulWidget {
  const _AnchoredPopover({
    required this.anchorContext,
    required this.navigator,
    required this.fallbackAnchor,
    required this.placement,
    required this.showArrow,
    required this.alignEnd,
    required this.popover,
  });

  /// Re-measured after every frame (window resize, keyboard, rotation) so
  /// the popover follows its anchor; [fallbackAnchor] once it is gone.
  final BuildContext anchorContext;
  final NavigatorState navigator;
  final Rect? fallbackAnchor;
  final KezinPopoverPlacement placement;
  final bool showArrow;
  final bool alignEnd;
  final Widget popover;

  @override
  State<_AnchoredPopover> createState() => _AnchoredPopoverState();
}

class _AnchoredPopoverState extends State<_AnchoredPopover> {
  late Rect? _anchor = widget.fallbackAnchor;

  Rect? _measure() => widget.anchorContext.mounted
      ? KezinPopover._anchorRect(widget.anchorContext, widget.navigator)
      : null;

  /// The anchor is laid out after this route is built, so a change is only
  /// visible after the frame: re-measure then and rebuild if it moved.
  void _followAnchor(Duration _) {
    if (!mounted) return;
    final measured = _measure();
    if (measured != null && measured != _anchor) {
      setState(() => _anchor = measured);
    }
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback(_followAnchor);
    final size = MediaQuery.sizeOf(context);
    final bounds = MediaQuery.paddingOf(context)
        .add(MediaQuery.viewInsetsOf(context))
        .add(const EdgeInsets.all(KezinSpacing.spacing8))
        .resolve(Directionality.of(context))
        .deflateRect(Offset.zero & size);
    final anchor =
        _anchor ?? Rect.fromCenter(center: bounds.center, width: 0, height: 0);
    final color = context.kezinColors.surfaceContainerLow;

    return CustomMultiChildLayout(
      delegate: KezinPopoverLayout(
        anchor: anchor,
        bounds: bounds,
        placement: widget.placement,
        textDirection: Directionality.of(context),
        arrow: widget.showArrow,
        alignEnd: widget.alignEnd,
        gap: KezinSpacing.spacing4,
      ),
      children: [
        LayoutId(id: KezinPopoverSlot.surface, child: widget.popover),
        if (widget.showArrow)
          for (final (slot, direction) in const [
            (KezinPopoverSlot.arrowUp, AxisDirection.up),
            (KezinPopoverSlot.arrowDown, AxisDirection.down),
            (KezinPopoverSlot.arrowLeft, AxisDirection.left),
            (KezinPopoverSlot.arrowRight, AxisDirection.right),
          ])
            LayoutId(
              id: slot,
              child: ExcludeSemantics(
                child: CustomPaint(
                  painter: KezinPopoverArrowPainter(
                    direction: direction,
                    color: color,
                  ),
                ),
              ),
            ),
      ],
    );
  }
}
