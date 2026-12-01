import 'package:admin_events/src/features/events/domain/entities/event_summary.dart';
import 'package:equatable/equatable.dart';

enum EventJoinPolicy { open, approval }

enum EventLanguage { ru, kk, en, other }

enum EventGender { female, male }

/// Why an event goes to review before publication (BRQ-04 4.6).
enum EventReviewReason {
  pilot,
  twoPerson,
  genderRestricted,
  stopWordAmbiguous,
  stopWordAutoHidden,
}

enum EventActorKind { organizer, moderator, system }

enum EventCancelledBy { organizer, moderator, system }

/// Whether the attendance of the event was recorded (BRQ-06).
enum EventRecordingStatus { pending, recorded, notRecorded }

class EventPhoto extends Equatable {
  const EventPhoto({required this.url, required this.altText});

  final String url;
  final String altText;

  @override
  List<Object?> get props => [url, altText];
}

class EventAgeGenderRestriction extends Equatable {
  const EventAgeGenderRestriction({
    required this.ageMin,
    required this.ageMax,
    required this.gender,
    required this.justification,
  });

  final int? ageMin;
  final int? ageMax;
  final EventGender? gender;
  final String justification;

  @override
  List<Object?> get props => [ageMin, ageMax, gender, justification];
}

class EventCounts extends Equatable {
  const EventCounts({
    required this.going,
    required this.confirmed,
    required this.waitlist,
    required this.pending,
  });

  final int going;
  final int confirmed;
  final int waitlist;
  final int pending;

  @override
  List<Object?> get props => [going, confirmed, waitlist, pending];
}

/// The review routing of an event (BRQ-13 R3, A1): the reasons, the
/// always-review mark and the deadlines, all the server's.
class EventReviewRouting extends Equatable {
  const EventReviewRouting({
    required this.reasons,
    required this.alwaysReview,
    required this.requestedAt,
    required this.targetDueAt,
    required this.dueAt,
    required this.postReviewFlagged,
    required this.reviewCaseId,
  });

  final List<EventReviewReason> reasons;
  final bool alwaysReview;
  final DateTime? requestedAt;

  /// The target deadline of the review (the server's).
  final DateTime? targetDueAt;

  /// The maximum deadline of the review (the server's).
  final DateTime? dueAt;
  final bool postReviewFlagged;

  /// The review case of the event, when there is one.
  final String? reviewCaseId;

  @override
  List<Object?> get props => [
    reasons,
    alwaysReview,
    requestedAt,
    targetDueAt,
    dueAt,
    postReviewFlagged,
    reviewCaseId,
  ];
}

class EventCancellationInfo extends Equatable {
  const EventCancellationInfo({
    required this.reasonCode,
    required this.reasonText,
    required this.cancelledBy,
    required this.countedInReputation,
    required this.cancelledAt,
  });

  final String reasonCode;
  final String? reasonText;
  final EventCancelledBy cancelledBy;
  final bool countedInReputation;
  final DateTime cancelledAt;

  @override
  List<Object?> get props => [
    reasonCode,
    reasonText,
    cancelledBy,
    countedInReputation,
    cancelledAt,
  ];
}

/// One step of the state history (`event_state_transitions`).
class EventTransition extends Equatable {
  const EventTransition({
    required this.fromState,
    required this.toState,
    required this.actorKind,
    required this.actorId,
    required this.caseId,
    required this.reason,
    required this.createdAt,
  });

  final EventLifecycle? fromState;
  final EventLifecycle toState;
  final EventActorKind actorKind;
  final String? actorId;
  final String? caseId;
  final String? reason;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    fromState,
    toState,
    actorKind,
    actorId,
    caseId,
    reason,
    createdAt,
  ];
}

/// One edit of a published event (`event_changes`).
class EventChange extends Equatable {
  const EventChange({
    required this.changedFields,
    required this.changedAt,
    required this.withinTwoHoursOfStart,
    required this.countedAsCancellation,
  });

  final List<String> changedFields;
  final DateTime changedAt;
  final bool withinTwoHoursOfStart;
  final bool countedAsCancellation;

  @override
  List<Object?> get props => [
    changedFields,
    changedAt,
    withinTwoHoursOfStart,
    countedAsCancellation,
  ];
}

/// The staff card of an event: every field staff may see, with the Private
/// Event address, the review routing and the state history (BRQ-13 S1 step
/// 3, S3, R3, R4, A1, R7). User content is shown as written, never
/// translated.
class StaffEvent extends Equatable {
  const StaffEvent({
    required this.eventId,
    required this.title,
    required this.description,
    required this.kind,
    required this.state,
    required this.categoryName,
    required this.languages,
    required this.cityName,
    required this.districtName,
    required this.startAt,
    required this.endAt,
    required this.address,
    required this.placeId,
    required this.meetingPointAddress,
    required this.meetingPointNote,
    required this.capacity,
    required this.joinPolicy,
    required this.restriction,
    required this.photos,
    required this.organizerId,
    required this.organizerName,
    required this.organizerDeleted,
    required this.counts,
    required this.review,
    required this.returnReason,
    required this.hiddenReason,
    required this.removedAt,
    required this.cancellation,
    required this.recordingStatus,
    required this.firstPublishedAt,
    required this.reviewRound,
    required this.unpublishedByAccountStatus,
    required this.createdAt,
    required this.transitions,
    required this.changes,
  });

  final String eventId;
  final String title;
  final String description;
  final EventKind kind;
  final EventLifecycle state;
  final String categoryName;
  final List<EventLanguage> languages;
  final String cityName;
  final String? districtName;
  final DateTime startAt;
  final DateTime endAt;
  final String address;
  final String? placeId;
  final String? meetingPointAddress;
  final String? meetingPointNote;
  final int capacity;
  final EventJoinPolicy joinPolicy;
  final EventAgeGenderRestriction? restriction;
  final List<EventPhoto> photos;
  final String organizerId;
  final String organizerName;
  final bool organizerDeleted;
  final EventCounts counts;
  final EventReviewRouting review;
  final String? returnReason;
  final String? hiddenReason;
  final DateTime? removedAt;
  final EventCancellationInfo? cancellation;
  final EventRecordingStatus recordingStatus;
  final DateTime? firstPublishedAt;
  final int reviewRound;
  final bool unpublishedByAccountStatus;
  final DateTime createdAt;
  final List<EventTransition> transitions;
  final List<EventChange> changes;

  /// A cancelled event has no Attendance tab (BRQ-13 A20, BRQ-06 A9).
  bool get hasAttendanceTab => state != EventLifecycle.cancelled;

  @override
  List<Object?> get props => [
    eventId,
    title,
    description,
    kind,
    state,
    categoryName,
    languages,
    cityName,
    districtName,
    startAt,
    endAt,
    address,
    placeId,
    meetingPointAddress,
    meetingPointNote,
    capacity,
    joinPolicy,
    restriction,
    photos,
    organizerId,
    organizerName,
    organizerDeleted,
    counts,
    review,
    returnReason,
    hiddenReason,
    removedAt,
    cancellation,
    recordingStatus,
    firstPublishedAt,
    reviewRound,
    unpublishedByAccountStatus,
    createdAt,
    transitions,
    changes,
  ];
}
