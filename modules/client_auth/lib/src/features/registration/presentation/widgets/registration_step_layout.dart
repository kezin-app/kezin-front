import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:material_ui/material_ui.dart';

/// One step of the registration: the app bar, the step number, a headline
/// and description, the step's [children] and its primary [action] at the
/// bottom.
class RegistrationStepLayout extends StatelessWidget {
  const RegistrationStepLayout({
    required this.step,
    required this.headline,
    required this.description,
    required this.children,
    required this.action,
    this.onBack,
    this.spacing = KezinSpacing.spacing24,
    super.key,
  });

  /// The total number of steps.
  static const steps = 3;

  /// From 1.
  final int step;
  final String headline;
  final String description;
  final List<Widget> children;
  final Widget action;

  /// Replaces the default back of the app bar (the first step closes the
  /// whole flow).
  final VoidCallback? onBack;

  /// The gap between the blocks (Figma 24; the profile step uses 16).
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.kezinColors;
    final text = context.kezinText;
    return Scaffold(
      appBar: KezinAppBar(
        title: l10n.registrationTitle,
        showBack: onBack == null ? null : true,
        onBack: onBack,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: KezinSpacing.spacing16,
                  vertical: KezinSpacing.spacing24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: spacing,
                  children: [
                    KezinStepIndicator(count: steps, currentIndex: step - 1),
                    Semantics(
                      header: true,
                      child: Text(
                        headline,
                        style: text.headlineSmall?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    Text(
                      description,
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    ...children,
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                KezinSpacing.spacing16,
                0,
                KezinSpacing.spacing16,
                KezinSpacing.spacing24,
              ),
              child: action,
            ),
          ],
        ),
      ),
    );
  }
}
