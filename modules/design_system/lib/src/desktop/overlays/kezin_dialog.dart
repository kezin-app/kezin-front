import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/overlays/internal/kezin_dialog_frame.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_action_button.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_focus_keeper.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_header.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_icon_badge.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_inherit.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_motion.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_route.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_scope.dart';
import 'package:design_system/src/common/overlays/kezin_overlay_action.dart';
import 'package:design_system/src/common/overlays/kezin_overlay_tone.dart';
import 'package:design_system/src/desktop/overlays/internal/kezin_dialog_actions.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Type` of `Desktop/Dialog`.
enum KezinDialogType {
  /// Header with close, a content slot and actions on `Surface`, at most
  /// 560 wide.
  standard,

  /// A centred icon badge, title and description on `Surface Container
  /// Lowest`, at most 400 wide: confirmations and results.
  alert,
}

/// Figma property `Length` of `Desktop/Dialog`.
enum KezinDialogLength {
  /// Hugs its content; the content scrolls only when the window is short.
  short,

  /// Takes the window height; the content scrolls between the fixed header
  /// and actions.
  long,
}

/// `Desktop/Dialog`: a modal panel in the centre of the window over a
/// scrim — Corner/Extra-large, padding 24, gap 24, at least 280 wide.
///
/// Standard: `headline/small` title with an optional close, [description]
/// and the [child] slot, then the actions. Alert: icon badge, centred title
/// and description, optional slot. Actions are Medium: Outlined secondary
/// at the start, Primary at the end, equal widths; when a label does not
/// fit they stack over the full width with the primary on top. A
/// destructive primary action is `Tone=Destructive`. Actions close the
/// dialog with their value. Open it with [KezinDialog.show]; the panel
/// itself has no route and can be shown inline.
class KezinDialog<T> extends StatelessWidget {
  const KezinDialog({
    required this.title,
    this.description,
    this.child,
    this.type = KezinDialogType.standard,
    this.tone = KezinOverlayTone.info,
    this.length = KezinDialogLength.short,
    this.showIcon = true,
    this.showClose,
    this.onClose,
    this.scrollable = true,
    this.primaryAction,
    this.secondaryAction,
    super.key,
  }) : assert(title != '', 'A dialog needs a title'),
       assert(
         secondaryAction == null || primaryAction != null,
         'A secondary action needs a primary action',
       ),
       assert(
         scrollable ||
             (length == KezinDialogLength.long &&
                 type == KezinDialogType.standard),
         'Only a long Standard dialog hands its content the height to '
         'scroll itself',
       );

  /// Figma `Title`.
  final String title;

  /// Figma `Description`; null is `Show Description=false`.
  final String? description;

  /// Figma `Content` (Standard) or `Slot` (Alert).
  final Widget? child;

  final KezinDialogType type;

  /// Figma `Tone` of the Alert type (its icon badge). A destructive
  /// Standard dialog is a destructive [primaryAction].
  final KezinOverlayTone tone;

  final KezinDialogLength length;

  /// Figma `Show Icon` of the Alert type.
  final bool showIcon;

  /// Figma `Show Close`; null shows it on Standard dialogs only.
  final bool? showClose;

  /// What the close control does instead of closing the dialog, for a form
  /// that asks before it is left.
  final VoidCallback? onClose;

  /// False (Long Standard only) gives [child] the remaining height instead of a
  /// scroll view, for content that scrolls itself (a list, a form).
  final bool scrollable;

  /// Figma `Primary Action`; null with [secondaryAction] null is
  /// `Show Actions=false`.
  final KezinOverlayAction<T>? primaryAction;

  /// Figma `Secondary Action`.
  final KezinOverlayAction<T>? secondaryAction;

  /// Opens the dialog from [builder] above a scrim and completes with the
  /// value of the action that closed it (null for close, the scrim, Escape
  /// or back).
  ///
  /// [dismissible] false keeps it open on the scrim, Escape and back. Focus
  /// moves into the dialog, stays there and returns to the opener when it
  /// closes. [maxWidth] defaults to 560 (Standard); pass
  /// `KezinSize.dialogAlertMaxWidth` for an alert.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool dismissible = true,
    double maxWidth = KezinSize.dialogMaxWidth,
    bool useRootNavigator = true,
  }) {
    final opener = context;
    return showDialog<T>(
      context: context,
      barrierDismissible: dismissible,
      useRootNavigator: useRootNavigator,
      animationStyle: KezinOverlayMotion.style(context),
      builder: (context) => KezinOverlayInherit(
        opener: opener,
        child: PopScope(
          canPop: dismissible,
          child: KezinOverlayFocusKeeper(
            child: KezinDialogFrame(
              minWidth: KezinSize.dialogMinWidth,
              maxWidth: maxWidth,
              child: Builder(builder: builder),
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
    final text = context.kezinText;
    final alert = type == KezinDialogType.alert;
    final description = this.description;
    final child = this.child;
    final primaryAction = this.primaryAction;
    final secondaryAction = this.secondaryAction;
    final closable = showClose ?? !alert;
    final long = length == KezinDialogLength.long;

    final heading = alert
        ? Padding(
            padding: const EdgeInsets.only(top: KezinSpacing.spacing8),
            child: Column(
              spacing: KezinSpacing.spacing16,
              children: [
                if (showIcon) KezinOverlayIconBadge(tone: tone),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: KezinSpacing.spacing8,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: text.headlineSmall?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    if (description != null)
                      Text(
                        description,
                        textAlign: TextAlign.center,
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          )
        : KezinOverlayHeader(
            title: title,
            style: text.headlineSmall?.copyWith(color: scheme.onSurface),
            gap: KezinSpacing.spacing16,
            onClose: closable
                ? onClose ?? () => KezinOverlayRoute.closeRoute<T>(owned)
                : null,
          );

    final body = !scrollable
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing16,
            children: [
              if (description != null)
                Text(
                  description,
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              if (child != null) Expanded(child: child),
            ],
          )
        : SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: alert ? KezinSpacing.spacing24 : KezinSpacing.spacing16,
              children: [
                // A short dialog scrolls as a whole when the window is
                // short (large text); a long one keeps its header fixed.
                if (alert)
                  heading
                else if (!long)
                  // 8 + the 16 gap: Figma's 24 under the header.
                  Padding(
                    padding: const EdgeInsets.only(
                      bottom: KezinSpacing.spacing8,
                    ),
                    child: heading,
                  ),
                if (!alert && description != null)
                  Text(
                    description,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ?child,
              ],
            ),
          );

    return KezinOverlayClaim(
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: title,
        child: Material(
          color: alert ? scheme.surfaceContainerLowest : scheme.surface,
          shape: KezinShape.shapeExtraLarge,
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(KezinSpacing.spacing24),
            child: Column(
              mainAxisSize: long ? MainAxisSize.max : MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing24,
              children: [
                if (!alert && long) heading,
                if (long) Expanded(child: body) else Flexible(child: body),
                if (primaryAction != null)
                  KezinDialogActions(
                    gap: KezinSpacing.spacing12,
                    primary: KezinOverlayActionButton<T>(
                      action: primaryAction,
                      type: KezinButtonType.primary,
                    ),
                    secondary: secondaryAction == null
                        ? null
                        : KezinOverlayActionButton<T>(
                            action: secondaryAction,
                            type: KezinButtonType.outlined,
                          ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
