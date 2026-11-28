import 'package:equatable/equatable.dart';
import 'package:shared/shared.dart';

/// What a verified SMS code led to (contract `AuthSignInResponse`,
/// BRQ-01 S3.4).
sealed class SmsSignInOutcome extends Equatable {
  const SmsSignInOutcome();
}

/// An existing account signed in; its tokens are stored.
final class SmsSignedIn extends SmsSignInOutcome {
  const SmsSignedIn({required this.userId, required this.consentRequired});

  final String userId;

  /// A new legal document version needs re-consent (BRQ-01 A22).
  final bool consentRequired;

  @override
  List<Object?> get props => [userId, consentRequired];
}

/// The number has no account yet: registration (S5) redeems [token].
final class SmsRegistrationRequired extends SmsSignInOutcome {
  const SmsRegistrationRequired({required this.token});

  final RegistrationToken token;

  @override
  List<Object?> get props => [token];
}
