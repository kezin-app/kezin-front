import 'package:client_events/src/features/event_organizer/domain/entities/join_request_outcome.dart';
import 'package:equatable/equatable.dart';

/// The answer to an approval or a decline.
class JoinRequestDecision extends Equatable {
  const JoinRequestDecision({required this.outcome, this.waitlistPosition});

  final JoinRequestOutcome outcome;
  final int? waitlistPosition;

  @override
  List<Object?> get props => [outcome, waitlistPosition];
}
