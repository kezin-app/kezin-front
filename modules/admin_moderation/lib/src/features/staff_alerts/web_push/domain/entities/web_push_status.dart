/// Where browser notifications stand for the signed-in staff member (BRQ-13
/// A2). The alerts list and badge of Story 202.11 work in every status.
enum WebPushStatus {
  /// Not looked at yet.
  unknown,

  /// The browser has no push.
  unsupported,

  /// The browser has not been asked and the explanation has not been shown.
  needsPrompt,

  /// Permission is granted and this browser's token is registered.
  registered,

  /// The browser blocks notifications.
  denied,

  /// The staff member closed the explanation without allowing; the browser
  /// was not asked.
  dismissed,

  /// Permission is granted but the token could not be registered.
  failed;

  /// The alerts screen explains that browser notifications are off.
  bool get isOff =>
      this == unsupported ||
      this == denied ||
      this == dismissed ||
      this == failed;
}
