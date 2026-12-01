part of 'incident_bloc.dart';

sealed class IncidentEvent extends Equatable {
  const IncidentEvent();

  @override
  List<Object?> get props => const [];
}

final class IncidentStartedEvent extends IncidentEvent {
  const IncidentStartedEvent(this.incidentId);

  final String incidentId;

  @override
  List<Object?> get props => [incidentId];
}

final class IncidentRefreshedEvent extends IncidentEvent {
  const IncidentRefreshedEvent();
}

/// An action answered with the updated incident.
final class IncidentReplacedEvent extends IncidentEvent {
  const IncidentReplacedEvent(this.incident);

  final Incident incident;

  @override
  List<Object?> get props => [incident];
}
