import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/common/domain/entities/event_review_reason.dart';
import 'package:admin_moderation/src/features/case/data/datasources/event_review_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/models/event_review_remote_response.dart';
import 'package:admin_moderation/src/features/case/data/repositories/event_review_repository_impl.dart';
import 'package:admin_moderation/src/features/case/domain/entities/event_review.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSource extends Mock implements EventReviewRemoteDataSource {}

void main() {
  late _MockSource source;
  late EventReviewRepositoryImpl repository;
  final requested = DateTime.utc(2026, 11, 27, 9);

  setUp(() {
    source = _MockSource();
    repository = EventReviewRepositoryImpl(source);
  });

  test('the review, the state and the round are mapped', () async {
    when(() => source.getEventReview('event-1')).thenAnswer(
      (_) async => EventReviewRemoteResponse(
        eventId: 'event-1',
        state: EventState.underReview,
        reviewRound: 3,
        review: AdminEventReview(
          reasons: const [
            AdminEventReviewReasonsItem.genderRestricted,
            AdminEventReviewReasonsItem.stopWordAmbiguous,
            AdminEventReviewReasonsItem.stopWordAutoHidden,
            AdminEventReviewReasonsItem.pilot,
            AdminEventReviewReasonsItem.twoPerson,
          ],
          alwaysReview: true,
          requestedAt: requested,
          targetDueAt: requested.add(const Duration(hours: 2)),
          dueAt: requested.add(const Duration(hours: 24)),
          postReviewFlagged: false,
          reviewCaseId: 'case-1',
        ),
      ),
    );

    final result = await repository.getReview('event-1');

    final review = result.getOrElse(() => throw StateError('failed'));
    expect(review.eventId, 'event-1');
    expect(review.state, ReviewedEventState.underReview);
    expect(review.isUnderReview, isTrue);
    expect(review.reviewRound, 3);
    expect(review.alwaysReview, isTrue);
    expect(review.postReviewFlagged, isFalse);
    expect(review.reasons, [
      EventReviewReason.genderRestricted,
      EventReviewReason.stopWordAmbiguous,
      EventReviewReason.stopWordAutoHidden,
      EventReviewReason.pilot,
      EventReviewReason.twoPerson,
    ]);
    expect(review.requestedAt, requested);
    expect(review.targetDueAt, requested.add(const Duration(hours: 2)));
    expect(review.dueAt, requested.add(const Duration(hours: 24)));
  });

  test('every event state is mapped', () async {
    final states = <EventState, ReviewedEventState>{
      EventState.draft: ReviewedEventState.draft,
      EventState.published: ReviewedEventState.published,
      EventState.hidden: ReviewedEventState.hidden,
      EventState.cancelled: ReviewedEventState.cancelled,
      EventState.completed: ReviewedEventState.completed,
    };
    for (final entry in states.entries) {
      when(() => source.getEventReview('event-1')).thenAnswer(
        (_) async => EventReviewRemoteResponse(
          eventId: 'event-1',
          state: entry.key,
          reviewRound: 1,
          review: const AdminEventReview(
            reasons: [AdminEventReviewReasonsItem.pilot],
            alwaysReview: false,
            requestedAt: null,
            targetDueAt: null,
            dueAt: null,
            postReviewFlagged: true,
            reviewCaseId: null,
          ),
        ),
      );

      final result = await repository.getReview('event-1');

      final review = result.getOrElse(() => throw StateError('failed'));
      expect(review.state, entry.value);
      expect(review.state.value, entry.key.value);
      expect(review.postReviewFlagged, isTrue);
    }
  });

  test('a server error keeps its error code', () async {
    when(() => source.getEventReview(any())).thenThrow(
      fakeAdminApiError(
        path: '/v1/admin/events/x',
        statusCode: 404,
        errorCode: 'EVENT_NOT_FOUND',
      ),
    );

    final result = await repository.getReview('x');

    final failure = result.swap().getOrElse(() => throw StateError('ok'));
    expect(failure, isA<AdminApiFailure>());
    expect((failure as AdminApiFailure).errorCode, 'EVENT_NOT_FOUND');
  });
}
