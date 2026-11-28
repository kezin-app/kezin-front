import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// What the fake server knows about an event under review before staff touch
/// it: why it is in review, whether the 24-hour auto-approval already
/// published it, and whether it publishes itself while a moderator reads it.
class FakeEventReviewSpec {
  const FakeEventReviewSpec({
    required this.reasons,
    this.alwaysReview = false,
    this.startsPublished = false,
    this.autoApprovesAfterFirstRead = false,
    this.round = 1,
  });

  final List<AdminEventReviewReasonsItem> reasons;

  /// Two-person, gender-restricted and ambiguous-match events (BRQ-13 R3).
  final bool alwaysReview;

  /// Auto-approved after 24 hours and flagged for post-publication review
  /// (BRQ-13 A1, AC4).
  final bool startsPublished;

  /// The 24-hour auto-approval fires right after the first read, so the
  /// moderator's decision meets `ADMIN_REPORT_TARGET_STATE_CONFLICT`
  /// (adversary F8).
  final bool autoApprovesAfterFirstRead;
  final int round;
}

/// The review state the fake server keeps for the events of the seeded
/// `event_review` cases, shared by the fake case, queue, action and review
/// data sources: which events were approved, declined or auto-approved.
/// Keys are event ids (`fake-target-<case id>`, the ids the fake case data
/// source gives the event of a case). It stands in for the events module's
/// storage until the backend exists.
@lazySingleton
class FakeEventReviews {
  static String eventIdOf(String caseId) => 'fake-target-$caseId';

  static const _pilot = [AdminEventReviewReasonsItem.pilot];

  static const _specs = <String, FakeEventReviewSpec>{
    'fake-target-case-C-2026-0445': FakeEventReviewSpec(reasons: _pilot),
    'fake-target-case-C-2026-0446': FakeEventReviewSpec(
      reasons: [AdminEventReviewReasonsItem.twoPerson],
      alwaysReview: true,
    ),
    'fake-target-case-C-2026-0447': FakeEventReviewSpec(
      reasons: _pilot,
      startsPublished: true,
    ),
    'fake-target-case-C-2026-0448': FakeEventReviewSpec(
      reasons: [
        AdminEventReviewReasonsItem.genderRestricted,
        AdminEventReviewReasonsItem.stopWordAmbiguous,
      ],
      alwaysReview: true,
    ),
    'fake-target-case-C-2026-0449': FakeEventReviewSpec(
      reasons: _pilot,
      autoApprovesAfterFirstRead: true,
    ),
  };

  final Map<String, AdminReportActionType> _decided = {};
  final Set<String> _autoApproved = {};

  /// The spec of the event, or null when it is not an event under review.
  FakeEventReviewSpec? specOf(String eventId) => _specs[eventId];

  /// A moderator approved or declined the event.
  bool isDecided(String eventId) => _decided.containsKey(eventId);

  EventState stateOf(String eventId) {
    final decision = _decided[eventId];
    if (decision == AdminReportActionType.approveEvent) {
      return EventState.published;
    }
    if (decision == AdminReportActionType.declineEvent) {
      return EventState.draft;
    }
    final spec = _specs[eventId];
    return (spec?.startsPublished ?? false) || _autoApproved.contains(eventId)
        ? EventState.published
        : EventState.underReview;
  }

  /// Whether the event waits for the post-publication review.
  bool isFlagged(String eventId) =>
      !isDecided(eventId) && stateOf(eventId) == EventState.published;

  /// The state the case's snapshot shows: the one when it was opened, before
  /// any auto-approval of the session.
  EventState snapshotStateOf(String eventId) =>
      (_specs[eventId]?.startsPublished ?? false)
      ? EventState.published
      : EventState.underReview;

  /// A moderator read the review: an event that auto-approves meanwhile
  /// does so now.
  void afterRead(String eventId) {
    if (_specs[eventId]?.autoApprovesAfterFirstRead ?? false) {
      _autoApproved.add(eventId);
    }
  }

  void decide(String eventId, AdminReportActionType type) =>
      _decided[eventId] = type;
}
