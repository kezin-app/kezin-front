abstract final class ClientAuthNavigationPaths {
  static const auth = 'auth';
  static const phone = 'phone';
  static const code = 'code';
  static const registration = 'registration';
  static const registrationConsents = 'consents';
  static const registrationBirthDate = 'birth-date';
  static const registrationStop = 'stop';
  static const registrationProfile = 'profile';

  /// A root path: the flow sits on the app's root router.
  static const phoneVerification = '/verify-phone';
  static const phoneVerificationLink = 'link';

  /// A root path (Story 104.1).
  static const riskAcknowledgment = '/risk-acknowledgment';
}
