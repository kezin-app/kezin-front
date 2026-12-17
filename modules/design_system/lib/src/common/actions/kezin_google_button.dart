import 'package:design_system/gen/assets.gen.dart';
import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_frame.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_style.dart';
import 'package:design_system/src/common/actions/kezin_apple_button.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/theme/kezin_color_scheme.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Theme` of `Shared/Button/Google`.
enum KezinGoogleButtonTheme {
  /// `Surface Container`, no stroke.
  neutral,

  /// `Surface Container Lowest` with an `Outline` stroke; the default on
  /// light screens, next to the Apple White Outline button.
  light,

  /// `Inverse Surface` with an `Outline` stroke.
  dark,
}

/// `Shared/Button/Google`: "Sign in with Google" per the Google Identity
/// branding guidelines, drawn from the Figma component on every platform.
///
/// The official full-colour "G", a 12 dp gap and the localized [title] in
/// `label/large`, centred. It fills the width of its parent, at least 140
/// wide and 48 high. Sign-in itself is the caller's job.
class KezinGoogleButton extends StatelessWidget {
  const KezinGoogleButton({
    required this.onPressed,
    this.title = KezinSignInTitle.continueWith,
    this.theme = KezinGoogleButtonTheme.light,
    super.key,
  });

  final VoidCallback? onPressed;

  /// Figma `Title`.
  final KezinSignInTitle title;

  /// Figma `Theme`.
  final KezinGoogleButtonTheme theme;

  @override
  Widget build(BuildContext context) {
    // Apple and Google fix these colors: the light design-system roles in both
    // themes, as drawn in Figma.
    final scheme = KezinColorScheme.light();
    final outline = BorderSide(
      color: scheme.outline,
      // The token decides the width, not Flutter's default.
      // ignore: avoid_redundant_argument_values
      width: KezinSize.strokeDefault,
    );
    final (
      Color background,
      Color content,
      BorderSide? border,
    ) = switch (theme) {
      KezinGoogleButtonTheme.neutral => (
        scheme.surfaceContainer,
        scheme.onSurface,
        null,
      ),
      KezinGoogleButtonTheme.light => (
        scheme.surfaceContainerLowest,
        scheme.onSurface,
        outline,
      ),
      KezinGoogleButtonTheme.dark => (
        scheme.inverseSurface,
        scheme.onInverseSurface,
        outline,
      ),
    };

    return KezinActionFrame(
      style: KezinActionStyle(
        background: background,
        border: border,
        content: content,
        stateLayer: content,
        focusRing: context.kezinElevations.focusIndicator.color,
      ),
      shape: KezinShape.shapeFull,
      enabled: onPressed != null,
      onTap: onPressed,
      minSize: const Size(
        KezinSize.brandButtonMinWidth,
        KezinSize.buttonMedium,
      ),
      padding: const EdgeInsets.symmetric(horizontal: KezinSpacing.spacing16),
      child: Align(
        heightFactor: 1,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: KezinSpacing.spacing12,
          children: [
            Assets.brand.googleLogo.svg(
              width: KezinSize.googleLogo,
              height: KezinSize.googleLogo,
            ),
            Flexible(
              child: Text(
                title.google(DesignSystemLocalizations.of(context)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.kezinText.labelLarge?.copyWith(color: content),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
