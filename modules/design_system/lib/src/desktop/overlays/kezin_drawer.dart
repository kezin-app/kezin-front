import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/feedback/kezin_progress.dart';
import 'package:design_system/src/common/overlays/internal/kezin_general_route.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_action_button.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_header.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_inherit.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_motion.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_route.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_scope.dart';
import 'package:design_system/src/common/overlays/kezin_overlay_action.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_motion.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:material_ui/material_ui.dart';

/// `Desktop/Drawer`: a modal side panel at the end edge of the window,
/// 480 wide (the window width at most) and as high as the window, on
/// `Surface` — a fixed header (`headline/small` title, close), the content
/// that fills and scrolls, and up to two Medium actions stacked over the
/// full width (Primary, then Outlined).
///
/// [loading] (Figma `Status=Loading`) shows an indeterminate linear
/// progress instead of the content and disables the primary action; an
/// error state is a `KezinStateView` passed as [child]. Open it with
/// [KezinDrawer.show]; the panel itself has no route.
class KezinDrawer<T> extends StatelessWidget {
  const KezinDrawer({
    required this.title,
    required this.child,
    this.loading = false,
    this.showClose = true,
    this.scrollable = true,
    this.primaryAction,
    this.secondaryAction,
    super.key,
  }) : assert(title != '', 'A drawer needs a title'),
       assert(
         secondaryAction == null || primaryAction != null,
         'A secondary action needs a primary action',
       );

  /// Figma `Title`.
  final String title;

  /// Figma `Content`.
  final Widget child;

  final bool loading;

  /// Figma `Show Close`.
  final bool showClose;

  /// False gives [child] the content height instead of a scroll view, for
  /// content that scrolls itself (a list, a form).
  final bool scrollable;

  /// Figma `Primary` action; null with [secondaryAction] null is
  /// `Show Actions=false`.
  final KezinOverlayAction<T>? primaryAction;
  final KezinOverlayAction<T>? secondaryAction;

  /// Opens the drawer from [builder]: it slides in from the end edge (the
  /// left in right-to-left text) over a scrim and completes with the value
  /// of the action that closed it (null for close, the scrim, Escape or
  /// back). [dismissible] false keeps it open on the scrim, Escape and
  /// back. Focus moves into the drawer and returns to the opener.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool dismissible = true,
    bool useRootNavigator = true,
  }) {
    final opener = context;
    final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
    // A general route does not carry the opener's theme like showDialog.
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    // Slide and edge follow the opener's direction, not the navigator's.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return navigator.push<T>(
      KezinGeneralRoute<T>(
        barrierDismissible: dismissible,
        barrierLabel: MaterialLocalizations.of(
          context,
        ).modalBarrierDismissLabel,
        barrierColor: context.kezinColors.scrim.withValues(
          alpha: KezinState.overlayScrim,
        ),
        transitionDuration: KezinOverlayMotion.duration(context),
        exitDuration: KezinOverlayMotion.exitDuration(context),
        transitionBuilder: (context, animation, _, child) => SlideTransition(
          position: Tween(begin: Offset(rtl ? -1 : 1, 0), end: Offset.zero)
              .animate(
                CurvedAnimation(
                  parent: animation,
                  curve: KezinMotion.easingEnter,
                  reverseCurve: KezinMotion.easingExit,
                ),
              ),
          child: child,
        ),
        pageBuilder: (context, _, _) => KezinOverlayInherit(
          opener: opener,
          themes: themes,
          child: PopScope(
            canPop: dismissible,
            child: Align(
              alignment: rtl ? Alignment.centerLeft : Alignment.centerRight,
              // 480 wide, or the whole window when it is narrower.
              child: SizedBox(
                width: KezinSize.drawerWidth,
                child: Builder(builder: builder),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The route this panel owns; null inline or nested in another panel.
    final owned = KezinOverlayScope.routeFor(context);
    final scheme = context.kezinColors;
    final primaryAction = this.primaryAction;
    final secondaryAction = this.secondaryAction;
    final padding = MediaQuery.paddingOf(context);

    return KezinOverlayClaim(
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: title,
        child: Material(
          color: scheme.surface,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              KezinSpacing.spacing24,
              KezinSpacing.spacing24 + padding.top,
              KezinSpacing.spacing24,
              KezinSpacing.spacing24 + padding.bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing24,
              children: [
                KezinOverlayHeader(
                  title: title,
                  style: context.kezinText.headlineSmall?.copyWith(
                    color: scheme.onSurface,
                  ),
                  gap: KezinSpacing.spacing16,
                  onClose: showClose
                      ? () => KezinOverlayRoute.closeRoute<T>(owned)
                      : null,
                ),
                Expanded(
                  child: loading
                      ? const Align(
                          alignment: Alignment.topCenter,
                          child: KezinProgress(),
                        )
                      : scrollable
                      ? SingleChildScrollView(child: child)
                      : child,
                ),
                if (primaryAction != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: KezinSpacing.spacing12,
                    children: [
                      KezinOverlayActionButton<T>(
                        action: loading
                            ? KezinOverlayAction<T>(
                                label: primaryAction.label,
                                enabled: false,
                                destructive: primaryAction.destructive,
                              )
                            : primaryAction,
                        type: KezinButtonType.primary,
                      ),
                      if (secondaryAction != null)
                        KezinOverlayActionButton<T>(
                          action: secondaryAction,
                          type: KezinButtonType.outlined,
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
