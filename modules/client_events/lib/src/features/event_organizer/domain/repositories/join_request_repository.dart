import 'package:client_events/src/features/event_organizer/domain/entities/join_request.dart';
import 'package:client_events/src/features/event_organizer/domain/entities/join_request_decision.dart';
import 'package:core/core.dart';

/// The organizer's side of join requests (`participations_list_join_requests`,
/// `participations_approve_join_request`,
/// `participations_decline_join_request`).
abstract interface class JoinRequestRepository {
  FutureEither<List<JoinRequest>> list(String eventId);

  FutureEither<JoinRequestDecision> approve(
    String eventId,
    String participationId,
  );

  FutureEither<JoinRequestDecision> decline(
    String eventId,
    String participationId,
  );
}
