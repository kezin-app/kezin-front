import 'package:client_feed/src/features/onboarding/domain/usecases/should_show_onboarding_use_case.dart';
import 'package:core/core.dart';

/// Opens the optional guest onboarding at the first launch (BRQ-01 S1 step
/// 1): only while it is due and only for a guest. A signed-in user never
/// sees it. Any failure leaves the app where it is; the onboarding is
/// optional and must never block anything. It reads whether the onboarding
/// is due from [ShouldShowOnboardingUseCase]; the app supplies the other
/// two answers.
class OnboardingLauncher {
  const OnboardingLauncher({required this.isGuest, required this.open});

  /// Completes once the user is known; true for a guest.
  final Future<bool> Function() isGuest;

  /// Pushes the onboarding over the app.
  final void Function() open;

  Future<void> run() async {
    try {
      final due = await sl<ShouldShowOnboardingUseCase>()(const NoParams());
      if (!due.getOrElse(() => false)) return;
      if (!await isGuest()) return;
      open();
    } on Object {
      return;
    }
  }
}
