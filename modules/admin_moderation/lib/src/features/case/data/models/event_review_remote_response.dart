import 'package:admin_api/admin_api.dart';

/// What `admin_events_get_event` says about the review of an event: the
/// review routing, the state and the review round. The rest of the staff
/// event card is not read here.
class EventReviewRemoteResponse {
  const EventReviewRemoteResponse({
    required this.eventId,
    required this.state,
    required this.reviewRound,
    required this.review,
  });

  factory EventReviewRemoteResponse.fromEvent(AdminEventResponse event) =>
      EventReviewRemoteResponse(
        eventId: event.eventId,
        state: event.state,
        reviewRound: event.reviewRound,
        review: event.review,
      );

  final String eventId;
  final EventState state;
  final int reviewRound;
  final AdminEventReview review;
}
