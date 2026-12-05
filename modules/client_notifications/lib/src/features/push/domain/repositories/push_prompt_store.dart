/// What the user already answered about push on this device, so the
/// explanation and the denied banner are shown once (BRQ-10 A1).
abstract interface class PushPromptStore {
  Future<bool> explanationShown();

  Future<void> markExplanationShown();

  Future<bool> deniedBannerDismissed();

  Future<void> markDeniedBannerDismissed();
}
