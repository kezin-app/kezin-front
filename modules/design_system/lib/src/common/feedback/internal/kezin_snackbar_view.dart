import 'dart:math' as math;

import 'package:design_system/src/common/feedback/internal/kezin_snackbar_action_button.dart';
import 'package:design_system/src/common/feedback/internal/kezin_snackbar_close_button.dart';
import 'package:design_system/src/common/feedback/internal/kezin_snackbar_layout.dart';
import 'package:design_system/src/common/feedback/kezin_snackbar.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/tokens/kezin_motion.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The body of `Mobile/Snackbar` and `Desktop/Snackbar` that
/// `KezinSnackbar.show` puts into a full-width Material `SnackBar`.
///
/// It places itself in that width with [KezinSnackbarLayout] on every
/// layout, so the mobile / desktop choice follows resizes and the size of
/// the `Scaffold`. `Inverse Surface`, Corner/Medium, `Elevation/3`; the
/// message in `body/medium` `Inverse On Surface`. One or two lines give
/// Figma's 48 / 64; a longer message keeps wrapping instead of being cut,
/// so failure texts are never truncated. The action stays inline while the
/// message keeps at least 160 beside it; otherwise it moves to its own row
/// at the end (`Layout=Stacked`).
///
/// It dismisses itself after 4 s (6 s with an action) unless a screen
/// reader is navigating and there is an action; then it waits and shows
/// Close. The timer pauses while the pointer is over it (desktop), while
/// focus is inside it and while it is pressed; [showTimer] draws it as the
/// 2 dp countdown while it counts down.
class KezinSnackbarView extends StatefulWidget {
  const KezinSnackbarView({
    required this.message,
    required this.tone,
    required this.showIcon,
    required this.showTimer,
    required this.onDismiss,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String message;
  final KezinSnackbarTone tone;
  final bool showIcon;
  final bool showTimer;

  /// Closes the snackbar; safe to call more than once.
  final VoidCallback onDismiss;
  final String? actionLabel;

  /// Runs the action and closes the snackbar, at most once.
  final VoidCallback? onAction;

  @override
  State<KezinSnackbarView> createState() => _KezinSnackbarViewState();
}

class _KezinSnackbarViewState extends State<KezinSnackbarView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _timer = AnimationController(
    vsync: this,
    duration: widget.actionLabel == null
        ? KezinMotion.snackbarDuration
        : KezinMotion.snackbarDurationWithAction,
  )..addStatusListener(_onTimerStatus);

  bool _autoDismiss = true;
  bool _desktop = false;
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;
  bool _acted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auto =
        !(widget.actionLabel != null &&
            MediaQuery.accessibleNavigationOf(context));
    _autoDismiss = auto;
    _syncTimer();
  }

  @override
  void dispose() {
    _timer.dispose();
    super.dispose();
  }

  void _onTimerStatus(AnimationStatus status) {
    if (status.isCompleted) widget.onDismiss();
  }

  bool get _paused => (_desktop && _hovered) || _focused || _pressed;

  void _syncTimer() {
    if (!_autoDismiss) {
      _timer
        ..stop()
        ..value = 0;
    } else if (_paused) {
      _timer.stop();
    } else if (!_timer.isAnimating && !_timer.isCompleted) {
      _timer.forward();
    }
  }

  void _update(VoidCallback change) {
    setState(change);
    _syncTimer();
  }

  void _onAction() {
    if (_acted) return;
    _acted = true;
    widget.onAction?.call();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final layout = KezinSnackbarLayout.of(constraints.maxWidth);
      _desktop = layout.desktop;
      final showClose =
          !_autoDismiss || (layout.desktop && widget.actionLabel == null);
      return Padding(
        padding: EdgeInsetsDirectional.only(
          start: layout.start,
          bottom: layout.bottom,
        ),
        child: Align(
          alignment: AlignmentDirectional.bottomStart,
          child: SizedBox(
            width: layout.width,
            child: Listener(
              onPointerDown: (_) => _update(() => _pressed = true),
              onPointerUp: (_) => _update(() => _pressed = false),
              onPointerCancel: (_) => _update(() => _pressed = false),
              child: MouseRegion(
                onEnter: (_) => _update(() => _hovered = true),
                onExit: (_) => _update(() => _hovered = false),
                child: Focus(
                  canRequestFocus: false,
                  skipTraversal: true,
                  onFocusChange: (value) => _update(() => _focused = value),
                  child: _SnackbarSurface(
                    message: widget.message,
                    tone: widget.tone,
                    showIcon: widget.showIcon,
                    showClose: showClose,
                    actionLabel: widget.actionLabel,
                    onAction: _onAction,
                    onClose: widget.onDismiss,
                    timer: widget.showTimer && _autoDismiss ? _timer : null,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// The visible snackbar: surface, content and the optional countdown.
class _SnackbarSurface extends StatelessWidget {
  const _SnackbarSurface({
    required this.message,
    required this.tone,
    required this.showIcon,
    required this.showClose,
    required this.onAction,
    required this.onClose,
    required this.timer,
    this.actionLabel,
  });

  final String message;
  final KezinSnackbarTone tone;
  final bool showIcon;
  final bool showClose;
  final String? actionLabel;
  final VoidCallback onAction;
  final VoidCallback onClose;

  /// Drives the countdown bar; null draws none.
  final Animation<double>? timer;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final actionLabel = this.actionLabel;
    final timer = this.timer;
    final iconColor = switch (tone) {
      KezinSnackbarTone.neutral ||
      KezinSnackbarTone.success => scheme.onInverseSurface,
      KezinSnackbarTone.info => scheme.inversePrimary,
      KezinSnackbarTone.warning => scheme.tertiaryContainer,
      KezinSnackbarTone.error => scheme.errorContainer,
    };
    final icon = showIcon ? KezinIcon(tone.icon, color: iconColor) : null;
    final text = Padding(
      padding: const EdgeInsets.symmetric(vertical: KezinSpacing.spacing12),
      child: Text(
        message,
        style: context.kezinText.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
      ),
    );
    final action = actionLabel == null
        ? null
        : KezinSnackbarActionButton(label: actionLabel, onPressed: onAction);
    final close = showClose
        ? KezinSnackbarCloseButton(onPressed: onClose)
        : null;

    final body = LayoutBuilder(
      builder: (context, constraints) {
        final stacked =
            actionLabel != null &&
            _messageWidth(context, constraints.maxWidth, actionLabel) <
                KezinSize.snackbarMessageMinWidth;
        final row = ConstrainedBox(
          constraints: const BoxConstraints(minHeight: KezinSize.snackbar),
          child: Row(
            spacing: KezinSpacing.spacing12,
            children: [
              ?icon,
              Expanded(child: text),
              if (!stacked) ?action,
              ?close,
            ],
          ),
        );
        return Padding(
          padding: EdgeInsetsDirectional.only(
            start: KezinSpacing.spacing16,
            end: KezinSpacing.spacing8,
            bottom: stacked ? KezinSpacing.spacing4 : 0,
          ),
          child: stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    row,
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: action,
                    ),
                  ],
                )
              : row,
        );
      },
    );

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: scheme.inverseSurface,
        shape: KezinShape.shapeMedium,
        shadows: context.kezinElevations.level3,
      ),
      child: ClipRRect(
        borderRadius: KezinShape.radiusMedium,
        child: Stack(
          children: [
            body,
            if (timer != null)
              Positioned.fill(
                child: Align(
                  alignment: AlignmentDirectional.bottomStart,
                  child: AnimatedBuilder(
                    animation: timer,
                    builder: (context, _) => FractionallySizedBox(
                      widthFactor: 1 - timer.value,
                      child: SizedBox(
                        height: KezinSize.snackbarTimer,
                        child: ColoredBox(color: scheme.tertiaryContainer),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Width left to the message on one row with the icon, the action of
  /// [label] and the close button, inside [width].
  double _messageWidth(BuildContext context, double width, String label) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: context.kezinText.labelLarge),
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final actionWidth = math.max(
      KezinSize.buttonMinWidth,
      painter.width + 2 * KezinSnackbarActionButton.sidePadding,
    );
    painter.dispose();
    return width -
        KezinSpacing.spacing16 -
        KezinSpacing.spacing8 -
        (showIcon ? KezinSize.icon + KezinSpacing.spacing12 : 0) -
        (KezinSpacing.spacing12 + actionWidth) -
        (showClose ? KezinSpacing.spacing12 + KezinSize.touchTargetMobile : 0);
  }
}
