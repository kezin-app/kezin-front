import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

/// What one request that changes an incident left behind; shared by the
/// blocs of the step and notify-users dialogs.
final class IncidentMutationState extends Equatable {
  const IncidentMutationState({
    this.status = const StateStatus.initial(),
    this.saved,
  });

  final StateStatus status;

  /// The incident the last successful request returned.
  final Incident? saved;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, saved];
}
