abstract final class AdminAuthNavigationPaths {
  static const signIn = 'sign-in';
  static const signInForm = '';

  /// The setup link opens `/#/sign-in/password-setup?token=<setup token>`
  /// (hash URLs keep the token out of server requests and `Referer`).
  static const passwordSetup = 'password-setup';
  static const passwordSetupTokenQuery = 'token';
}
