part of 'register_incident_bloc.dart';

final class RegisterIncidentState extends Equatable {
  const RegisterIncidentState({
    this.status = const StateStatus.initial(),
    this.saved,
  });

  final StateStatus status;

  /// The incident the server opened, with its authority deadline.
  final Incident? saved;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, saved];
}
