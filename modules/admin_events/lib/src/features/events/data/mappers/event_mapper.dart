import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_events/src/features/events/domain/entities/event_summary.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';

extension EventTypeMapper on api.EventType {
  EventKind toEntity() => switch (this) {
    api.EventType.public => EventKind.public,
    api.EventType.private => EventKind.private,
  };
}

extension EventKindMapper on EventKind {
  api.EventType toApi() => switch (this) {
    EventKind.public => api.EventType.public,
    EventKind.private => api.EventType.private,
  };
}

extension EventStateMapper on api.EventState {
  EventLifecycle toEntity() => switch (this) {
    api.EventState.draft => EventLifecycle.draft,
    api.EventState.underReview => EventLifecycle.underReview,
    api.EventState.published => EventLifecycle.published,
    api.EventState.hidden => EventLifecycle.hidden,
    api.EventState.cancelled => EventLifecycle.cancelled,
    api.EventState.completed => EventLifecycle.completed,
  };
}

extension EventLifecycleMapper on EventLifecycle {
  api.EventState toApi() => switch (this) {
    EventLifecycle.draft => api.EventState.draft,
    EventLifecycle.underReview => api.EventState.underReview,
    EventLifecycle.published => api.EventState.published,
    EventLifecycle.hidden => api.EventState.hidden,
    EventLifecycle.cancelled => api.EventState.cancelled,
    EventLifecycle.completed => api.EventState.completed,
  };
}

extension EventListItemMapper on api.AdminEventListItem {
  EventSummary toEntity() => EventSummary(
    eventId: eventId,
    title: title,
    kind: type.toEntity(),
    state: state.toEntity(),
    categoryName: category.name,
    organizerId: organizer.userId,
    organizerName: organizer.displayName,
    organizerDeleted: organizer.isDeleted,
    startAt: startAt,
    endAt: endAt,
    capacity: capacity,
    goingCount: goingCount,
    alwaysReview: alwaysReview,
    postReviewFlagged: postReviewFlagged,
    reviewDueAt: reviewDueAt,
    removedAt: removedAt,
    createdAt: createdAt,
  );
}

extension EventPageMapper on api.AdminEventPageResponse {
  EventSummaryPage toEntity() => EventSummaryPage(
    items: [for (final item in items) item.toEntity()],
    page: pagination.page,
    totalPages: pagination.totalPages < 1 ? 1 : pagination.totalPages,
    totalItems: pagination.totalItems,
  );
}

extension StaffEventMapper on api.AdminEventResponse {
  StaffEvent toEntity() {
    final restriction = this.restriction;
    final cancellation = this.cancellation;
    final meetingPoint = this.meetingPoint;
    final district = this.district;
    return StaffEvent(
      eventId: eventId,
      title: title,
      description: description,
      kind: type.toEntity(),
      state: state.toEntity(),
      categoryName: category.name,
      languages: [
        for (final language in languages)
          switch (language) {
            api.SpokenLanguage.ru => EventLanguage.ru,
            api.SpokenLanguage.kk => EventLanguage.kk,
            api.SpokenLanguage.en => EventLanguage.en,
            api.SpokenLanguage.other => EventLanguage.other,
          },
      ],
      cityName: city.name,
      districtName: district?.name,
      startAt: startAt,
      endAt: endAt,
      address: location.address.text,
      placeId: location.placeId,
      meetingPointAddress: meetingPoint?.address.text,
      meetingPointNote: meetingPoint?.note,
      capacity: capacity,
      joinPolicy: switch (joinPolicy) {
        api.AdminEventResponseJoinPolicy.open => EventJoinPolicy.open,
        api.AdminEventResponseJoinPolicy.approval => EventJoinPolicy.approval,
      },
      restriction: restriction == null
          ? null
          : EventAgeGenderRestriction(
              ageMin: restriction.ageMin,
              ageMax: restriction.ageMax,
              gender: switch (restriction.gender) {
                api.AdminEventRestrictionGender.female => EventGender.female,
                api.AdminEventRestrictionGender.male => EventGender.male,
                null => null,
              },
              justification: restriction.justification,
            ),
      photos: [
        for (final photo in photos)
          EventPhoto(url: photo.url, altText: photo.altText ?? ''),
      ],
      organizerId: organizer.userId,
      organizerName: organizer.displayName,
      organizerDeleted: organizer.isDeleted,
      counts: EventCounts(
        going: counts.goingCount,
        confirmed: counts.confirmedCount,
        waitlist: counts.waitlistCount,
        pending: counts.pendingCount,
      ),
      review: EventReviewRouting(
        reasons: [
          for (final reason in review.reasons)
            switch (reason) {
              api.AdminEventReviewReasonsItem.pilot => EventReviewReason.pilot,
              api.AdminEventReviewReasonsItem.twoPerson =>
                EventReviewReason.twoPerson,
              api.AdminEventReviewReasonsItem.genderRestricted =>
                EventReviewReason.genderRestricted,
              api.AdminEventReviewReasonsItem.stopWordAmbiguous =>
                EventReviewReason.stopWordAmbiguous,
              api.AdminEventReviewReasonsItem.stopWordAutoHidden =>
                EventReviewReason.stopWordAutoHidden,
            },
        ],
        alwaysReview: review.alwaysReview,
        requestedAt: review.requestedAt,
        targetDueAt: review.targetDueAt,
        dueAt: review.dueAt,
        postReviewFlagged: review.postReviewFlagged,
        reviewCaseId: review.reviewCaseId,
      ),
      returnReason: returnReason,
      hiddenReason: hiddenReason,
      removedAt: removedAt,
      cancellation: cancellation == null
          ? null
          : EventCancellationInfo(
              reasonCode: cancellation.reasonCode,
              reasonText: cancellation.reasonText,
              cancelledBy: switch (cancellation.cancelledBy) {
                api.AdminEventCancellationCancelledBy.organizer =>
                  EventCancelledBy.organizer,
                api.AdminEventCancellationCancelledBy.moderator =>
                  EventCancelledBy.moderator,
                api.AdminEventCancellationCancelledBy.system =>
                  EventCancelledBy.system,
              },
              countedInReputation: cancellation.countedInReputation,
              cancelledAt: cancellation.cancelledAt,
            ),
      recordingStatus: switch (recordingStatus) {
        api.RecordingStatus.pending => EventRecordingStatus.pending,
        api.RecordingStatus.recorded => EventRecordingStatus.recorded,
        api.RecordingStatus.notRecorded => EventRecordingStatus.notRecorded,
      },
      firstPublishedAt: firstPublishedAt,
      reviewRound: reviewRound,
      unpublishedByAccountStatus: unpublishedByAccountStatus,
      createdAt: createdAt,
      transitions: [
        for (final step in transitions)
          EventTransition(
            fromState: step.fromState?.toEntity(),
            toState: step.toState.toEntity(),
            actorKind: switch (step.actorKind) {
              api.AdminEventTransitionActorKind.organizer =>
                EventActorKind.organizer,
              api.AdminEventTransitionActorKind.moderator =>
                EventActorKind.moderator,
              api.AdminEventTransitionActorKind.system => EventActorKind.system,
            },
            actorId: step.actorId,
            caseId: step.caseId,
            reason: step.reason,
            createdAt: step.createdAt,
          ),
      ],
      changes: [
        for (final change in changes)
          EventChange(
            changedFields: change.changedFields,
            changedAt: change.changedAt,
            withinTwoHoursOfStart: change.withinTwoHoursOfStart,
            countedAsCancellation: change.countedAsCancellation,
          ),
      ],
    );
  }
}
