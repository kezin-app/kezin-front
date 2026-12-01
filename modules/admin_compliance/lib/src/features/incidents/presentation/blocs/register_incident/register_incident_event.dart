part of 'register_incident_bloc.dart';

sealed class RegisterIncidentEvent extends Equatable {
  const RegisterIncidentEvent();

  @override
  List<Object?> get props => const [];
}

final class RegisterIncidentSubmittedEvent extends RegisterIncidentEvent {
  const RegisterIncidentSubmittedEvent(this.request);

  final RegisterIncidentRequest request;

  @override
  List<Object?> get props => [request];
}

/// Forget the last result: the dialog opens clean.
final class RegisterIncidentResetEvent extends RegisterIncidentEvent {
  const RegisterIncidentResetEvent();
}
