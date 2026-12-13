import 'package:admin_moderation/src/common/domain/entities/event_review_reason.dart';
import 'package:admin_moderation/src/features/case/domain/entities/event_review.dart';

import 'queue_fixtures.dart';

/// A review of an event; every part has a default a test overrides.
EventReview eventReview({
  String eventId = 'target-1',
  ReviewedEventState state = ReviewedEventState.underReview,
  int round = 1,
  List<EventReviewReason> reasons = const [EventReviewReason.pilot],
  bool alwaysReview = false,
  bool flagged = false,
}) => EventReview(
  eventId: eventId,
  state: state,
  reviewRound: round,
  reasons: reasons,
  alwaysReview: alwaysReview,
  postReviewFlagged: flagged,
  requestedAt: fixtureNow.subtract(const Duration(hours: 1)),
  targetDueAt: fixtureNow.add(const Duration(hours: 1)),
  dueAt: fixtureNow.add(const Duration(hours: 23)),
);
