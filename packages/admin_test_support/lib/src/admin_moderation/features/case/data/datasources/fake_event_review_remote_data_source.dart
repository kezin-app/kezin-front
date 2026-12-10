// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/case/data/datasources/event_review_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/models/event_review_remote_response.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_event_reviews.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_report_seed.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:flutter/foundation.dart';

/// A seeded test double for `admin_events_get_event` until the events backend
/// exists. It plays the server: the review routing of the event of each
/// seeded `event_review` case (reasons, `always_review`, the 2-hour target
/// and the 24-hour maximum counted from the request, the state, the round),
/// what a decision of [FakeEventReviews] changed, and
/// `EVENT_NOT_FOUND` (404) for any other id. An event of the seed
/// auto-approves right after a moderator first read it, so the conflict of
/// a decision on a published event can be tried (BRQ-13 A1, AC4).
class FakeEventReviewRemoteDataSource implements EventReviewRemoteDataSource {
  FakeEventReviewRemoteDataSource(FakeEventReviews reviews)
    : this.withClock(
        DateTime.now,
        delay: const Duration(milliseconds: 300),
        reviews: reviews,
      );

  @visibleForTesting
  FakeEventReviewRemoteDataSource.withClock(
    this._now, {
    this.delay = Duration.zero,
    FakeEventReviews? reviews,
  }) : _reviews = reviews ?? FakeEventReviews();

  final DateTime Function() _now;
  final Duration delay;
  final FakeEventReviews _reviews;

  static const _maximum = Duration(hours: 24);

  static bool _isEventOf(AdminReportQueueItem item, String eventId) {
    final caseId = item.caseId;
    return caseId != null && FakeEventReviews.eventIdOf(caseId) == eventId;
  }

  static const getOp = 'moderation_event_review.get';

  @override
  Future<EventReviewRemoteResponse> getEventReview(String eventId) async {
    await FakeCallControl.instance.enter(getOp);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final spec = _reviews.specOf(eventId);
    final item = [
      for (final item in FakeReportSeed.seed(_now().toUtc()))
        if (_isEventOf(item, eventId)) item,
    ].firstOrNull;
    if (spec == null || item == null) {
      throw fakeAdminApiError(
        path: '/v1/admin/events/$eventId',
        statusCode: 404,
        errorCode: 'EVENT_NOT_FOUND',
      );
    }
    final requestedAt = item.deadlines.createdAt;
    final response = EventReviewRemoteResponse(
      eventId: eventId,
      state: _reviews.stateOf(eventId),
      reviewRound: spec.round,
      review: AdminEventReview(
        reasons: spec.reasons,
        alwaysReview: spec.alwaysReview,
        requestedAt: requestedAt,
        targetDueAt: item.deadlines.targetDueAt,
        dueAt: requestedAt.add(_maximum),
        postReviewFlagged: _reviews.isFlagged(eventId),
        reviewCaseId: item.caseId,
      ),
    );
    _reviews.afterRead(eventId);
    return response;
  }
}
