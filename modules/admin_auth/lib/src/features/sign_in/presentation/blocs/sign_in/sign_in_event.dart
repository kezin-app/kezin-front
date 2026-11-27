part of 'sign_in_bloc.dart';

@Freezed(copyWith: false)
sealed class SignInEvent with _$SignInEvent {
  const factory SignInEvent.emailChanged(String email) =
      SignInEmailChangedEvent;

  const factory SignInEvent.passwordChanged(String password) =
      SignInPasswordChangedEvent;

  /// Submits the form; ignored while it is empty, loading or locked.
  const factory SignInEvent.submitted() = SignInSubmittedEvent;

  /// The lockout time has passed: the form is enabled again.
  const factory SignInEvent.lockExpired() = SignInLockExpiredEvent;
}
