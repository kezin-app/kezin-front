part of 'password_setup_bloc.dart';

/// State of [PasswordSetupBloc]. Written by hand (not freezed) so that
/// [toString] never prints a password or the setup token: bloc transitions
/// are logged.
final class PasswordSetupState extends Equatable {
  const PasswordSetupState({
    this.token = '',
    this.password = '',
    this.confirmation = '',
    this.status = const StateStatus.initial(),
    this.failure,
    this.linkInvalid = false,
  });

  /// The setup token from the link.
  final String token;
  final String password;
  final String confirmation;
  final StateStatus status;

  /// The last failure: a rule broken by the entries, a weak password or a
  /// request failure. Cleared by the next edit or submit.
  final Failure? failure;

  /// The link is used, expired or malformed: the full-screen state tells the
  /// person to ask the Admin for a new one.
  final bool linkInvalid;

  /// The fields and the button are enabled.
  bool get isEditable => !status.isLoading && !linkInvalid;

  bool get canSubmit =>
      isEditable && password.isNotEmpty && confirmation.isNotEmpty;

  /// Copies the state; pass `null` to [failure] to clear it.
  PasswordSetupState copyWith({
    String? password,
    String? confirmation,
    StateStatus? status,
    Object? failure = _unchanged,
    bool? linkInvalid,
  }) => PasswordSetupState(
    token: token,
    password: password ?? this.password,
    confirmation: confirmation ?? this.confirmation,
    status: status ?? this.status,
    failure: identical(failure, _unchanged)
        ? this.failure
        : failure as Failure?,
    linkInvalid: linkInvalid ?? this.linkInvalid,
  );

  static const Object _unchanged = Object();

  @override
  List<Object?> get props => [
    token,
    password,
    confirmation,
    status,
    failure,
    linkInvalid,
  ];

  @override
  String toString() =>
      'PasswordSetupState(token: ***, password: ***, confirmation: ***, '
      'status: $status, failure: $failure, linkInvalid: $linkInvalid)';
}
