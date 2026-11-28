part of 'sign_in_bloc.dart';

/// Events of [SignInBloc]. Written by hand (not freezed) so that
/// [toString] never prints the password: bloc events are logged.
sealed class SignInEvent extends Equatable {
  const SignInEvent();

  /// The screen opened: reads why the last session ended, if it did.
  const factory SignInEvent.started() = SignInStartedEvent;

  const factory SignInEvent.emailChanged(String email) =
      SignInEmailChangedEvent;

  const factory SignInEvent.passwordChanged(String password) =
      SignInPasswordChangedEvent;

  /// Submits the form; ignored while it is empty, loading or locked.
  const factory SignInEvent.submitted() = SignInSubmittedEvent;

  /// The lockout time has passed: the form is enabled again.
  const factory SignInEvent.lockExpired() = SignInLockExpiredEvent;

  @override
  List<Object?> get props => const [];
}

final class SignInStartedEvent extends SignInEvent {
  const SignInStartedEvent();

  @override
  String toString() => 'SignInEvent.started()';
}

final class SignInEmailChangedEvent extends SignInEvent {
  const SignInEmailChangedEvent(this.email);

  final String email;

  @override
  List<Object?> get props => [email];

  @override
  String toString() => 'SignInEvent.emailChanged($email)';
}

final class SignInPasswordChangedEvent extends SignInEvent {
  const SignInPasswordChangedEvent(this.password);

  final String password;

  @override
  List<Object?> get props => [password];

  @override
  String toString() => 'SignInEvent.passwordChanged(***)';
}

final class SignInSubmittedEvent extends SignInEvent {
  const SignInSubmittedEvent();

  @override
  String toString() => 'SignInEvent.submitted()';
}

final class SignInLockExpiredEvent extends SignInEvent {
  const SignInLockExpiredEvent();

  @override
  String toString() => 'SignInEvent.lockExpired()';
}
