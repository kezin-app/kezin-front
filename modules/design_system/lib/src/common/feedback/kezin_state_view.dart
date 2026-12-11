import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/containers/internal/kezin_finite_width.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/illustrations/kezin_illustration.dart';
import 'package:design_system/src/foundation/illustrations/kezin_illustrations.dart';
import 'package:design_system/src/foundation/theme/kezin_desktop_theme.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Type` of `Shared/StateView` and the illustration it
/// shows by default.
enum KezinStateViewType {
  /// Nothing to show yet; illustration `Empty`.
  empty(KezinIllustrations.empty),

  /// Loading failed; illustration `Server Error`.
  error(KezinIllustrations.serverError),

  /// No connection; illustration `Offline`.
  offline(KezinIllustrations.offline),

  /// A permission is missing; illustration `Location Off`.
  noPermission(KezinIllustrations.locationOff);

  const KezinStateViewType(this.illustration);

  /// The Figma default `Illustration` of the type.
  final KezinIllustrations illustration;
}

/// `Shared/StateView`: the empty, error, offline or missing-permission
/// state of a section or a list, inside the screen. A full-screen result
/// is `KezinAnswerPage`.
///
/// A centred column (padding 24, gap 16): the decorative illustration of
/// the [type] at 160 × 120, the [title] (`title/large` `On Surface`), the
/// [description] (`body/medium` `On Surface Variant`) and, when
/// [actionLabel] is given (`Show Action`), a `Shared/Button/Primary` Medium
/// across the width, or hugging its label with [expandAction] false (a
/// label needs its callback). The title is a heading.
/// Texts wrap and are never cut. Fills the width its
/// parent gives (358 where it is unbounded).
class KezinStateView extends StatelessWidget {
  const KezinStateView({
    required this.title,
    required this.description,
    this.type = KezinStateViewType.empty,
    this.illustration,
    this.actionLabel,
    this.onAction,
    this.actionLoading = false,
    this.expandAction,
    super.key,
  }) : assert(
         actionLabel == null || onAction != null,
         'An action label needs its callback',
       );

  /// Figma `Title`.
  final String title;

  /// Figma `Description`.
  final String description;
  final KezinStateViewType type;

  /// Figma `Illustration` swap; null uses the illustration of the [type].
  final KezinIllustrations? illustration;

  /// Figma `Show Action` and its label; null hides the action.
  final String? actionLabel;
  final VoidCallback? onAction;

  /// The action is running (for example a retry): its button shows its
  /// loading state and ignores taps while the view stays as it is.
  final bool actionLoading;

  /// Whether the action fills the width; false hugs its label, centred.
  /// Null fills it on a phone and hugs under [KezinDesktopTheme].
  final bool? expandAction;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final actionLabel = this.actionLabel;

    return KezinFiniteWidth(
      fallback: KezinSize.stateViewDefaultWidth,
      child: Padding(
        padding: const EdgeInsets.all(KezinSpacing.spacing24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: KezinSpacing.spacing16,
          children: [
            Center(
              child: KezinIllustration(
                illustration ?? type.illustration,
                width: KezinSize.stateViewIllustrationWidth,
              ),
            ),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: text.titleLarge?.copyWith(color: scheme.onSurface),
              ),
            ),
            Text(
              description,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (actionLabel != null)
              Align(
                heightFactor: 1,
                child: KezinButton(
                  label: actionLabel,
                  onPressed: onAction,
                  loading: actionLoading,
                  expand: expandAction ?? !KezinDesktopTheme.of(context),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
