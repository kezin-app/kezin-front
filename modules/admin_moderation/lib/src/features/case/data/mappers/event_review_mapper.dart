import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_moderation/src/common/domain/entities/event_review_reason.dart';
import 'package:admin_moderation/src/features/case/data/models/event_review_remote_response.dart';
import 'package:admin_moderation/src/features/case/domain/entities/event_review.dart';

extension EventReviewRemoteMapper on EventReviewRemoteResponse {
  EventReview toEntity() => EventReview(
    eventId: eventId,
    state: state.toEntity(),
    reviewRound: reviewRound,
    reasons: [for (final reason in review.reasons) reason.toEntity()],
    alwaysReview: review.alwaysReview,
    postReviewFlagged: review.postReviewFlagged,
    requestedAt: review.requestedAt,
    targetDueAt: review.targetDueAt,
    dueAt: review.dueAt,
  );
}

extension EventStateEntityMapper on api.EventState {
  ReviewedEventState toEntity() => switch (this) {
    api.EventState.draft => ReviewedEventState.draft,
    api.EventState.underReview => ReviewedEventState.underReview,
    api.EventState.published => ReviewedEventState.published,
    api.EventState.hidden => ReviewedEventState.hidden,
    api.EventState.cancelled => ReviewedEventState.cancelled,
    api.EventState.completed => ReviewedEventState.completed,
  };
}

extension EventReviewReasonEntityMapper on api.AdminEventReviewReasonsItem {
  EventReviewReason toEntity() => switch (this) {
    api.AdminEventReviewReasonsItem.pilot => EventReviewReason.pilot,
    api.AdminEventReviewReasonsItem.twoPerson => EventReviewReason.twoPerson,
    api.AdminEventReviewReasonsItem.genderRestricted =>
      EventReviewReason.genderRestricted,
    api.AdminEventReviewReasonsItem.stopWordAmbiguous =>
      EventReviewReason.stopWordAmbiguous,
    api.AdminEventReviewReasonsItem.stopWordAutoHidden =>
      EventReviewReason.stopWordAutoHidden,
  };
}
