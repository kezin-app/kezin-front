import 'package:design_system/gen/assets.gen.dart';
import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_frame.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_style.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/theme/kezin_color_scheme.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// The title of a third-party sign-in button. Apple and Google allow only
/// these three wordings, localized by the design system.
enum KezinSignInTitle {
  signIn,
  signUp,
  continueWith;

  String apple(DesignSystemLocalizations l10n) => switch (this) {
    signIn => l10n.appleButtonSignIn,
    signUp => l10n.appleButtonSignUp,
    continueWith => l10n.appleButtonContinue,
  };

  String google(DesignSystemLocalizations l10n) => switch (this) {
    signIn => l10n.googleButtonSignIn,
    signUp => l10n.googleButtonSignUp,
    continueWith => l10n.googleButtonContinue,
  };
}

/// Figma property `Style` of `Shared/Button/Apple`.
enum KezinAppleButtonStyle {
  /// On white and light backgrounds; the default.
  whiteOutline(SignInWithAppleButtonStyle.whiteOutlined),

  /// On light backgrounds when Apple is the main sign-in option.
  black(SignInWithAppleButtonStyle.black),

  /// Only on dark backgrounds.
  white(SignInWithAppleButtonStyle.white);

  const KezinAppleButtonStyle(this.system);

  /// The matching style of the system button drawn on iOS.
  final SignInWithAppleButtonStyle system;
}

/// `Shared/Button/Apple`: "Sign in with Apple" per the Apple HIG.
///
/// On iOS it is the system-styled `SignInWithAppleButton` of
/// `sign_in_with_apple`, given the localized [title], the standard height and
/// the mapped [style]. Elsewhere it is drawn from the Figma component: the
/// official logo as tall as the button and the title at 43 % of the height.
/// It fills the width of its parent, at least 140 wide. Sign-in itself is
/// the caller's job.
class KezinAppleButton extends StatelessWidget {
  const KezinAppleButton({
    required this.onPressed,
    this.title = KezinSignInTitle.continueWith,
    this.style = KezinAppleButtonStyle.whiteOutline,
    super.key,
  });

  final VoidCallback? onPressed;

  /// Figma `Title`.
  final KezinSignInTitle title;

  /// Figma `Style`.
  final KezinAppleButtonStyle style;

  /// Apple HIG: the title is 43 % of the button height.
  static const double _titleScale = 0.43;

  @override
  Widget build(BuildContext context) {
    final text = title.apple(DesignSystemLocalizations.of(context));

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      return SignInWithAppleButton(
        onPressed: onPressed,
        text: text,
        height: KezinSize.buttonMedium,
        style: style.system,
        borderRadius: KezinShape.radiusFull,
      );
    }

    // Apple and Google fix these colors: the light design-system roles in both
    // themes, as drawn in Figma.
    final scheme = KezinColorScheme.light();
    final (Color background, Color content) = switch (style) {
      KezinAppleButtonStyle.black => (scheme.shadow, scheme.onPrimary),
      KezinAppleButtonStyle.whiteOutline || KezinAppleButtonStyle.white => (
        scheme.surfaceContainerLowest,
        scheme.shadow,
      ),
    };

    return KezinActionFrame(
      style: KezinActionStyle(
        background: background,
        border: style == KezinAppleButtonStyle.whiteOutline
            ? BorderSide(
                color: content,
                // The token decides the width, not Flutter's default.
                // ignore: avoid_redundant_argument_values
                width: KezinSize.strokeDefault,
              )
            : null,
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
          children: [
            Assets.brand.appleLogo.svg(
              height: KezinSize.buttonMedium,
              colorFilter: ColorFilter.mode(content, BlendMode.srcIn),
            ),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.kezinText.labelLarge?.copyWith(
                  fontSize: KezinSize.buttonMedium * _titleScale,
                  color: content,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
