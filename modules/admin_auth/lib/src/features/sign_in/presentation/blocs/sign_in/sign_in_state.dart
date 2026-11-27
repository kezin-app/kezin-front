part of 'sign_in_bloc.dart';

@freezed
sealed class SignInState with _$SignInState {
  const factory SignInState({
    @Default('') String email,
    @Default('') String password,
    @Default(StateStatus.initial()) StateStatus status,

    /// The last sign-in failure, shown above the fields until the next
    /// submit (or until the lockout ends).
    Failure? failure,

    /// End of a lockout (`details.blocked_until`); the form is disabled
    /// until then.
    DateTime? lockedUntil,
  }) = _SignInState;

  const SignInState._();

  bool get isLocked => lockedUntil != null;

  /// The fields and the button are enabled.
  bool get isEditable => !status.isLoading && !isLocked;

  bool get canSubmit =>
      isEditable && email.trim().isNotEmpty && password.isNotEmpty;
}
