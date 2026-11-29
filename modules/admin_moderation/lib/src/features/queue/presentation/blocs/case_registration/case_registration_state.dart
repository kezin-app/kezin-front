part of 'case_registration_bloc.dart';

final class CaseRegistrationState extends Equatable {
  const CaseRegistrationState({
    this.status = const StateStatus.initial(),
    this.registered,
  });

  final StateStatus status;

  /// The case the last successful registration created.
  final RegisteredCase? registered;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, registered];
}
