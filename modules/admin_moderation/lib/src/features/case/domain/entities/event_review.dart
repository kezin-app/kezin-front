import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:equatable/equatable.dart';

/// The state of the reviewed event (`EventState`).
enum ReviewedEventState {
  draft('draft'),
  underReview('under_review'),
  published('published'),
  hidden('hidden'),
  cancelled('cancelled'),
  completed('completed');

  const ReviewedEventState(this.value);

  /// The contract's value, also what an action sends as the state the
  /// moderator saw (`expected_target_state`).
  final String value;
}

/// Why an event is in review (`AdminEventReview.reasons`; BRQ-04 S4, S5.3,
/// S5.4; BRQ-13 R3).
enum EventReviewReason {
  pilot,
  twoPerson,
  genderRestricted,
  stopWordAmbiguous,
  stopWordAutoHidden,
}

/// The review routing of the event of an `event_review` case, as the server
/// sent it (`admin_events_get_event`: `review`, `state`, `review_round`).
/// The client computes none of it: not the 2-hour target, not the 24-hour
/// maximum (BRQ-04 S4 step 1; BRQ-13 R1).
final class EventReview extends Equatable {
  const EventReview({
    required this.eventId,
    required this.state,
    required this.reviewRound,
    required this.reasons,
    required this.alwaysReview,
    required this.postReviewFlagged,
    this.requestedAt,
    this.targetDueAt,
    this.dueAt,
  });

  final String eventId;
  final ReviewedEventState state;

  /// Sent with an approve or decline; the server rejects the decision when
  /// the round changed (adversary F8).
  final int reviewRound;
  final List<EventReviewReason> reasons;

  /// Two-person Public Events, events with a gender restriction and
  /// ambiguous stop-word matches always stay in human review (BRQ-13 R3).
  final bool alwaysReview;

  /// The event was auto-approved after 24 hours and waits for the
  /// post-publication review (BRQ-13 A1, AC4).
  final bool postReviewFlagged;
  final DateTime? requestedAt;

  /// The 2-hour target (09:00-23:00 Almaty), from the server.
  final DateTime? targetDueAt;

  /// The 24-hour maximum, from the server.
  final DateTime? dueAt;

  /// The event still waits for a pre-publication decision.
  bool get isUnderReview => state == ReviewedEventState.underReview;

  /// The event is published, by auto-approval or by another moderator: the
  /// review is then a post-publication one.
  bool get isPublished => state == ReviewedEventState.published;

  @override
  List<Object?> get props => [
    eventId,
    state,
    reviewRound,
    reasons,
    alwaysReview,
    postReviewFlagged,
    requestedAt,
    targetDueAt,
    dueAt,
  ];
}

/// What a moderator decides on an event under review (BRQ-04 S4 step 2).
enum EventReviewDecision {
  /// `approve_event`: the event is published.
  approve(CaseActionType.approveEvent),

  /// `decline_event`: the event returns to draft; rule and reason needed.
  decline(CaseActionType.declineEvent),

  /// `approve_event` on an event the 24-hour auto-approval published and
  /// flagged: it stays published and the post-publication review is closed
  /// with no measure (BRQ-13 AC4).
  keepPublished(CaseActionType.approveEvent);

  const EventReviewDecision(this.actionType);

  final CaseActionType actionType;
}
