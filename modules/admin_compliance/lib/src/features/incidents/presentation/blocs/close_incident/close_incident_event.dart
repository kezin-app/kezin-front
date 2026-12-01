part of 'close_incident_bloc.dart';

sealed class CloseIncidentEvent extends Equatable {
  const CloseIncidentEvent();

  @override
  List<Object?> get props => const [];
}

final class CloseIncidentSubmittedEvent extends CloseIncidentEvent {
  const CloseIncidentSubmittedEvent({
    required this.incidentId,
    required this.classification,
    required this.request,
  });

  final String incidentId;
  final IncidentClassification classification;
  final CloseIncidentRequest request;

  @override
  List<Object?> get props => [incidentId, classification, request];
}

/// Forget the last result: the dialog opens clean.
final class CloseIncidentResetEvent extends CloseIncidentEvent {
  const CloseIncidentResetEvent();
}
