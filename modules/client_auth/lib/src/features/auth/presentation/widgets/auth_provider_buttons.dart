import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// "Continue with Apple" and "Continue with Google" under the phone
/// sign-in (BRQ-01 S4): only the buttons the platform offers, disabled
/// while a sign-in runs, with a progress line while a provider sign-in
/// runs.
///
/// The Apple button on iOS is the system button of `sign_in_with_apple`
/// (Apple HIG, Story 101.4 D1); this widget only gives it the enabled
/// state and the screen-reader state.
class AuthProviderButtons extends StatelessWidget {
  const AuthProviderButtons({
    required this.showApple,
    required this.showGoogle,
    required this.enabled,
    required this.signingIn,
    required this.onApple,
    required this.onGoogle,
    super.key,
  });

  final bool showApple;
  final bool showGoogle;

  /// False while any sign-in (SMS or provider) runs.
  final bool enabled;

  /// A provider sign-in runs.
  final bool signingIn;

  final VoidCallback onApple;
  final VoidCallback onGoogle;

  @override
  Widget build(BuildContext context) {
    if (!showApple && !showGoogle) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: [
        Text(
          l10n.authOr,
          textAlign: TextAlign.center,
          style: context.kezinText.bodyMedium?.copyWith(
            color: context.kezinColors.onSurfaceVariant,
          ),
        ),
        if (showApple)
          Semantics(
            container: true,
            enabled: enabled,
            child: KezinAppleButton(onPressed: enabled ? onApple : null),
          ),
        if (showGoogle) KezinGoogleButton(onPressed: enabled ? onGoogle : null),
        if (signingIn) KezinProgress(semanticLabel: l10n.authProviderSigningIn),
      ],
    );
  }
}
