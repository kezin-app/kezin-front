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
    this.sessionEndReason,
  });

  final String email;
  final String password;
  final StateStatus status;

  /// The last sign-in failure, shown above the fields until the next
  /// submit (or until the lockout ends).
  final Failure? failure;

  /// End of a lockout (`details.blocked_until`); the form is disabled
  /// until then.
  final DateTime? lockedUntil;

  /// Why the server ended the last session (idle or revoked), shown above
  /// the form (BRQ-13 A16).
  final StaffSessionEndReason? sessionEndReason;

  bool get isLocked => lockedUntil != null;

  /// The fields and the button are enabled.
  bool get isEditable => !status.isLoading && !isLocked;

  bool get canSubmit =>
      isEditable && email.trim().isNotEmpty && password.isNotEmpty;

  /// Copies the state; pass `null` to [failure] or [lockedUntil] to clear
  /// them.
  SignInState copyWith({
    String? email,
    String? password,
    StateStatus? status,
    Object? failure = _unchanged,
    Object? lockedUntil = _unchanged,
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
    sessionEndReason,
  ];

  @override
  String toString() =>
      'SignInState(email: $email, password: ***, status: $status, '
      'failure: $failure, lockedUntil: $lockedUntil, '
      'sessionEndReason: $sessionEndReason)';
}
