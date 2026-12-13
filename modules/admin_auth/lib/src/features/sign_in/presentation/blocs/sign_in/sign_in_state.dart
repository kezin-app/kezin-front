part of 'sign_in_bloc.dart';

/// State of [SignInBloc]. Written by hand (not freezed) so that [toString]
/// never prints the password: bloc transitions are logged.
final class SignInState extends Equatable {
  const SignInState({
    this.email = '',
    this.password = '',
    this.status = const StateStatus.initial(),
    this.failure,
    this.lockedUntil,
    this.lockedEmail,
    this.sessionEndReason,
  });

  final String email;
  final String password;
  final StateStatus status;

  /// The last sign-in failure, shown above the fields until the next
  /// submit (or until the lockout ends).
  final Failure? failure;

  /// End of a lockout (`details.blocked_until`).
  final DateTime? lockedUntil;

  /// The account the lockout belongs to, as [accountOf] writes it: the lock
  /// is per account, so other accounts can still sign in.
  final String? lockedEmail;

  /// Why the server ended the last session (idle or revoked), shown above
  /// the form (BRQ-13 A16).
  final StaffSessionEndReason? sessionEndReason;

  /// The e-mail in the form is the locked one.
  bool get isLocked => lockedUntil != null && accountOf(email) == lockedEmail;

  /// The fields are enabled.
  bool get isEditable => !status.isLoading;

  bool get canSubmit =>
      isEditable && !isLocked && email.trim().isNotEmpty && password.isNotEmpty;

  /// The failure to show: a lockout message only beside the locked e-mail.
  Failure? get visibleFailure =>
      failure is StaffAccountLockedFailure && lockedUntil != null && !isLocked
      ? null
      : failure;

  /// The server ignores case and surrounding spaces in the e-mail.
  static String accountOf(String email) => email.trim().toLowerCase();

  /// Copies the state; pass `null` to [failure], [lockedUntil] or
  /// [lockedEmail] to clear them.
  SignInState copyWith({
    String? email,
    String? password,
    StateStatus? status,
    Object? failure = _unchanged,
    Object? lockedUntil = _unchanged,
    Object? lockedEmail = _unchanged,
    Object? sessionEndReason = _unchanged,
  }) => SignInState(
    email: email ?? this.email,
    password: password ?? this.password,
    status: status ?? this.status,
    failure: identical(failure, _unchanged)
        ? this.failure
        : failure as Failure?,
    lockedUntil: identical(lockedUntil, _unchanged)
        ? this.lockedUntil
        : lockedUntil as DateTime?,
    lockedEmail: identical(lockedEmail, _unchanged)
        ? this.lockedEmail
        : lockedEmail as String?,
    sessionEndReason: identical(sessionEndReason, _unchanged)
        ? this.sessionEndReason
        : sessionEndReason as StaffSessionEndReason?,
  );

  static const Object _unchanged = Object();

  @override
  List<Object?> get props => [
    email,
    password,
    status,
    failure,
    lockedUntil,
    lockedEmail,
    sessionEndReason,
  ];

  @override
  String toString() =>
      'SignInState(email: $email, password: ***, status: $status, '
      'failure: $failure, lockedUntil: $lockedUntil, '
      'lockedEmail: $lockedEmail, '
      'sessionEndReason: $sessionEndReason)';
}
