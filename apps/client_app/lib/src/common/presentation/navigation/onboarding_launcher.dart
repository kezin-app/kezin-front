/// Opens the optional guest onboarding at the first launch (BRQ-01 S1 step
/// 1): only while it is due and only for a guest. A signed-in user never
/// sees it. Any failure leaves the app where it is; the onboarding is
/// optional and must never block anything.
class OnboardingLauncher {
  const OnboardingLauncher({
    required this.isDue,
    required this.isGuest,
    required this.open,
  });

  /// The onboarding was neither finished nor skipped yet.
  final Future<bool> Function() isDue;

  /// Completes once the user is known; true for a guest.
  final Future<bool> Function() isGuest;

  /// Pushes the onboarding over the app.
  final void Function() open;

  Future<void> run() async {
    try {
      if (!await isDue()) return;
      if (!await isGuest()) return;
      open();
    } on Object {
      return;
    }
  }
}
