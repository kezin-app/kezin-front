part of 'password_setup_bloc.dart';

/// Events of [PasswordSetupBloc]. Written by hand (not freezed) so that
/// [toString] never prints a password: bloc events are logged.
sealed class PasswordSetupEvent extends Equatable {
  const PasswordSetupEvent();

  const factory PasswordSetupEvent.passwordChanged(String password) =
      PasswordSetupPasswordChangedEvent;

  const factory PasswordSetupEvent.confirmationChanged(String confirmation) =
      PasswordSetupConfirmationChangedEvent;

  /// Submits the form; ignored while a field is empty, while loading or
  /// for an invalid link.
  const factory PasswordSetupEvent.submitted() = PasswordSetupSubmittedEvent;

  @override
  List<Object?> get props => const [];
}

final class PasswordSetupPasswordChangedEvent extends PasswordSetupEvent {
  const PasswordSetupPasswordChangedEvent(this.password);

  final String password;

  @override
  List<Object?> get props => [password];

  @override
  String toString() => 'PasswordSetupEvent.passwordChanged(***)';
}

final class PasswordSetupConfirmationChangedEvent extends PasswordSetupEvent {
  const PasswordSetupConfirmationChangedEvent(this.confirmation);

  final String confirmation;

  @override
  List<Object?> get props => [confirmation];

  @override
  String toString() => 'PasswordSetupEvent.confirmationChanged(***)';
}

final class PasswordSetupSubmittedEvent extends PasswordSetupEvent {
  const PasswordSetupSubmittedEvent();

  @override
  String toString() => 'PasswordSetupEvent.submitted()';
}
