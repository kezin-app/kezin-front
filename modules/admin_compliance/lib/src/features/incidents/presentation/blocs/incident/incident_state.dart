part of 'incident_bloc.dart';

final class IncidentState extends Equatable {
  const IncidentState({
    this.status = const StateStatus.initial(),
    this.incidentId = '',
    this.incident,
  });

  final StateStatus status;
  final String incidentId;
  final Incident? incident;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, incidentId, incident];
}
