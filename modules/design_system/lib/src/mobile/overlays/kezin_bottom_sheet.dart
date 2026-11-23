import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_action_button.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_close_button.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_header.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_icon_badge.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_inherit.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_motion.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_route.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_scope.dart';
import 'package:design_system/src/common/overlays/kezin_overlay_action.dart';
import 'package:design_system/src/common/overlays/kezin_overlay_tone.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:design_system/src/mobile/overlays/internal/kezin_drag_handle.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Size` of `Mobile/BottomSheet`.
enum KezinBottomSheetSize {
  /// Hugs its content: a short choice (up to five items), a message.
  medium,

  /// Fills the window height: long lists, forms, search; the body
  /// scrolls and the actions stay at the bottom.
  expanded,
}

/// Figma property `Type` of `Mobile/BottomSheet`.
enum KezinBottomSheetType {
  /// Title, text and / or slot on `Surface`.
  sheet,

  /// A centred icon badge, title and description on `Surface Container
  /// Lowest`: the mobile confirmation of an irreversible action.
  alert,
}

/// `Mobile/BottomSheet`: a modal panel at the bottom of the window, at most
/// 640 wide, Corner/Extra-large on top, with a handle, a header, a body
/// (text [content] and / or the [child] slot) that scrolls when long, and
/// up to two Medium actions stacked over the full width (Primary, then
/// Secondary).
///
/// The close button shows only without actions (Figma v1.2: the second
/// action closes) unless [showClose] says otherwise. Actions close the
/// sheet with their value. Open it with [KezinBottomSheet.show]; the panel
/// itself has no route and can be shown inline.
class KezinBottomSheet<T> extends StatelessWidget {
  const KezinBottomSheet({
    this.title,
    this.content,
    this.child,
    this.size = KezinBottomSheetSize.medium,
    this.type = KezinBottomSheetType.sheet,
    this.tone = KezinOverlayTone.info,
    this.showIcon = true,
    this.showHandle = true,
    this.showClose,
    this.scrollable = true,
    this.primaryAction,
    this.secondaryAction,
    super.key,
  }) : assert(
         scrollable ||
             (size == KezinBottomSheetSize.expanded &&
                 type == KezinBottomSheetType.sheet),
         'Only an expanded Sheet hands its slot the height to scroll itself',
       ),
       assert(
         type == KezinBottomSheetType.sheet || title != null,
         'An alert sheet needs a title',
       ),
       assert(
         secondaryAction == null || primaryAction != null,
         'A secondary action needs a primary action',
       );

  /// Figma `Title`; an Alert needs one.
  final String? title;

  /// Figma `Content` (Sheet) or `Description` (Alert); null is
  /// `Show Content=false`.
  final String? content;

  /// Figma `Slot`: a menu, a list or a form; null is `Show Slot=false`.
  final Widget? child;

  final KezinBottomSheetSize size;
  final KezinBottomSheetType type;

  /// Figma `Tone` of the Alert type (its icon badge).
  final KezinOverlayTone tone;

  /// Figma `Show Icon` of the Alert type.
  final bool showIcon;

  /// Figma `Show Handle`.
  final bool showHandle;

  /// Figma `Show Close`; null shows it only without actions, and never
  /// when not [scrollable] (that slot brings its own header and Close).
  final bool? showClose;

  /// False (expanded Sheet only) gives [child] the remaining height instead
  /// of a scroll view, for a slot that scrolls itself and keeps its own
  /// actions in view (for example a filter panel).
  final bool scrollable;

  /// Figma `Primary action`; null with [secondaryAction] null is
  /// `Show Actions=false`.
  final KezinOverlayAction<T>? primaryAction;

  /// Figma `Secondary action`.
  final KezinOverlayAction<T>? secondaryAction;

  /// Opens the sheet from [builder] above a scrim and completes with the
  /// value of the action that closed it (null for close, the scrim, a drag
  /// down, Escape or back).
  ///
  /// [dismissible] false keeps it open on the scrim, drag, Escape and back;
  /// only its actions or close button close it. The sheet stays inside the
  /// top safe area, pads the bottom inset and rises above the keyboard.
  /// Focus moves into the sheet and returns to the opener when it closes.
  /// [useRootNavigator] opens it above the app's navigation bar when the
  /// opener sits in a nested navigator.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool dismissible = true,
    bool useRootNavigator = false,
  }) {
    final opener = context;
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: useRootNavigator,
      isDismissible: dismissible,
      enableDrag: dismissible,
      showDragHandle: false,
      // The panel draws its own surface (Sheet and Alert differ).
      backgroundColor: context.kezinColors.surface.withValues(alpha: 0),
      elevation: 0,
      constraints: const BoxConstraints(
        maxWidth: KezinSize.bottomSheetMaxWidth,
      ),
      sheetAnimationStyle: KezinOverlayMotion.style(context),
      builder: (context) => KezinOverlayInherit(
        opener: opener,
        child: PopScope(
          canPop: dismissible,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Builder(builder: builder),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final alert = type == KezinBottomSheetType.alert;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return KezinOverlayClaim(
      child: Material(
        color: alert ? scheme.surfaceContainerLowest : scheme.surface,
        shape: KezinShape.shapeExtraLargeTop,
        clipBehavior: Clip.antiAlias,
        child: alert
            ? _AlertBody<T>(sheet: this, bottomInset: bottomInset)
            : _SheetBody<T>(sheet: this, bottomInset: bottomInset),
      ),
    );
  }
}

class _SheetBody<T> extends StatelessWidget {
  const _SheetBody({required this.sheet, required this.bottomInset});

  final KezinBottomSheet<T> sheet;
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final expanded = sheet.size == KezinBottomSheetSize.expanded;
    final title = sheet.title;
    final content = sheet.content;
    final child = sheet.child;
    final primaryAction = sheet.primaryAction;
    final showClose =
        sheet.showClose ?? (sheet.scrollable && primaryAction == null);
    // Medium: the sides are on the header, text and actions, the slot runs
    // edge to edge. Expanded: 16 at the sides of the whole sheet.
    final side = expanded ? KezinSpacing.spacing16 : KezinSpacing.spacing0;
    final inner = expanded ? KezinSpacing.spacing0 : KezinSpacing.spacing16;
    final actionSide = expanded
        ? KezinSpacing.spacing8
        : KezinSpacing.spacing24;
    final bottom = primaryAction != null
        ? KezinSpacing.spacing40
        : KezinSpacing.spacing24;

    final contentText = content == null
        ? null
        : Padding(
            padding: EdgeInsets.symmetric(horizontal: inner),
            child: Text(
              content,
              style: text.bodyLarge?.copyWith(color: scheme.onSurface),
            ),
          );
    final body = sheet.scrollable
        ? SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing8,
              children: [?contentText, ?child],
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing8,
            children: [
              ?contentText,
              if (child != null) Expanded(child: child),
            ],
          );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        side,
        KezinSpacing.spacing24,
        side,
        bottom + bottomInset,
      ),
      child: Column(
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing16,
        children: [
          if (sheet.showHandle) const KezinDragHandle(),
          if (title != null || showClose)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: inner),
              child: KezinOverlayHeader(
                title: title ?? '',
                style: text.titleLarge?.copyWith(color: scheme.onSurface),
                gap: KezinSpacing.spacing8,
                onClose: showClose
                    ? () => KezinOverlayRoute.close<T>(context)
                    : null,
              ),
            ),
          if (expanded) Expanded(child: body) else Flexible(child: body),
          if (primaryAction != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: actionSide),
              child: _StackedActions<T>(
                primary: primaryAction,
                secondary: sheet.secondaryAction,
              ),
            ),
        ],
      ),
    );
  }
}

class _AlertBody<T> extends StatelessWidget {
  const _AlertBody({required this.sheet, required this.bottomInset});

  final KezinBottomSheet<T> sheet;
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final content = sheet.content;
    final child = sheet.child;
    final primaryAction = sheet.primaryAction;
    final showClose = sheet.showClose ?? primaryAction == null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        KezinSpacing.spacing24,
        KezinSpacing.spacing12,
        KezinSpacing.spacing24,
        KezinSpacing.spacing40 + bottomInset,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing24,
        children: [
          if (sheet.showHandle) const KezinDragHandle(),
          if (showClose)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: KezinOverlayCloseButton(
                onPressed: () => KezinOverlayRoute.close<T>(context),
              ),
            ),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: KezinSpacing.spacing24,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: KezinSpacing.spacing8),
                    child: Column(
                      spacing: KezinSpacing.spacing16,
                      children: [
                        if (sheet.showIcon)
                          KezinOverlayIconBadge(tone: sheet.tone),
                        Semantics(
                          header: true,
                          child: Text(
                            sheet.title ?? '',
                            textAlign: TextAlign.center,
                            style: text.headlineSmall?.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        if (content != null)
                          Text(
                            content,
                            textAlign: TextAlign.center,
                            style: text.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  ?child,
                ],
              ),
            ),
          ),
          if (primaryAction != null)
            _StackedActions<T>(
              primary: primaryAction,
              secondary: sheet.secondaryAction,
            ),
        ],
      ),
    );
  }
}

/// The sheet's `Actions`: Medium buttons over the full width, Primary on
/// top and Secondary below, 8 apart.
class _StackedActions<T> extends StatelessWidget {
  const _StackedActions({required this.primary, this.secondary});

  final KezinOverlayAction<T> primary;
  final KezinOverlayAction<T>? secondary;

  @override
  Widget build(BuildContext context) {
    final secondary = this.secondary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing8,
      children: [
        KezinOverlayActionButton<T>(
          action: primary,
          type: KezinButtonType.primary,
        ),
        if (secondary != null)
          KezinOverlayActionButton<T>(
            action: secondary,
            type: KezinButtonType.secondary,
          ),
      ],
    );
  }
}
