import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:shared/shared.dart';

/// Keeps or drops the registration token a sign-in returned, the same for
/// SMS and Apple / Google (BRQ-01 S3.4, S4.2), and names the outcome for
/// analytics.
extension SignInOutcomeTokenX on SignInOutcome {
  /// Holds the token of a new identity, clears it for a sign-in.
  void applyTo(RegistrationTokenHolder holder) {
    switch (this) {
      case SignedIn():
        holder.clear();
      case RegistrationRequired(:final token):
        holder.hold(token);
    }
  }

  /// `signed_in` or `registration_required`.
  String get analyticsName => switch (this) {
    SignedIn() => 'signed_in',
    RegistrationRequired() => 'registration_required',
  };
}
