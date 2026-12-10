import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/queue/data/models/queue_remote_request.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_actions.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_event_reviews.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_action_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_case_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_event_review_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/queue/data/datasources/fake_queue_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

String? _errorCode(Object? body) {
  if (body is! Map<String, Object?>) return null;
  final details = body['details'];
  return details is Map<String, Object?>
      ? details['error_code'] as String?
      : null;
}

String _eventOf(String number) => 'fake-target-case-C-2026-$number';

AdminReportActionCreateRequest _decision(
  AdminReportActionType type, {
  String number = '0445',
  EventState? expected = EventState.underReview,
  int? round = 1,
  String? rule,
  String? reason,
  AdminReportActionTargetType targetType = AdminReportActionTargetType.event,
}) => AdminReportActionCreateRequest(
  caseId: 'case-C-2026-$number',
  actionType: type,
  targetType: targetType,
  targetId: _eventOf(number),
  ruleCode: rule == null ? null : AdminReportRuleCode(rule),
  reason: reason,
  severity: null,
  restrictionKind: null,
  durationDays: null,
  isInterim: false,
  isSuspectedMinor: false,
  revertsActionId: null,
  automatedDecisionId: null,
  evidenceRef: null,
  authorityOrderRef: null,
  expectedTargetState: expected,
  reviewRound: round,
);

void main() {
  // A Friday, 10:00 UTC, like the other fakes' tests.
  final now = DateTime.utc(2026, 11, 27, 10);
  late FakeEventReviews reviews;
  late FakeCaseRemoteDataSource cases;
  late FakeActionRemoteDataSource actions;
  late FakeEventReviewRemoteDataSource review;
  late FakeQueueRemoteDataSource queue;

  setUp(() {
    reviews = FakeEventReviews();
    final written = FakeCaseActions();
    cases = FakeCaseRemoteDataSource.withClock(
      () => now,
      actions: written,
      eventReviews: reviews,
    );
    actions = FakeActionRemoteDataSource.withClock(
      cases,
      () => now,
      null,
      actions: written,
      eventReviews: reviews,
    );
    review = FakeEventReviewRemoteDataSource.withClock(
      () => now,
      reviews: reviews,
    );
    queue = FakeQueueRemoteDataSource.withClock(
      () => now,
      eventReviews: reviews,
    );
  });

  Future<void> expectStatus(Future<Object?> call, int status, String code) =>
      expectLater(
        call,
        throwsA(
          isA<DioException>()
              .having((e) => e.response?.statusCode, 'status', status)
              .having((e) => _errorCode(e.response?.data), 'code', code),
        ),
      );

  Future<List<String>> queueNumbers() async {
    final page = await queue.listQueue(
      const QueueRemoteRequest(
        pageNumber: 1,
        limit: 50,
        sortKey: 'legal_due_at',
        sortingMethod: AdminUsersListAccountDeletionsSortingMethod.asc,
        caseKind: [AdminReportCaseKind.eventReview],
      ),
    );
    return [for (final item in page.items) item.caseNumber ?? ''];
  }

  group('the review of an event', () {
    test(
      'a pilot review has its reasons, target and 24-hour maximum',
      () async {
        final response = await review.getEventReview(_eventOf('0445'));

        expect(response.state, EventState.underReview);
        expect(response.reviewRound, 1);
        expect(response.review.reasons, [AdminEventReviewReasonsItem.pilot]);
        expect(response.review.alwaysReview, isFalse);
        expect(response.review.postReviewFlagged, isFalse);
        final requested = response.review.requestedAt ?? now;
        expect(response.review.dueAt, requested.add(const Duration(hours: 24)));
        expect(
          response.review.targetDueAt,
          requested.add(const Duration(hours: 2)),
        );
      },
    );

    test(
      'two-person and gender-restricted events are always reviewed',
      () async {
        final two = await review.getEventReview(_eventOf('0446'));
        final gender = await review.getEventReview(_eventOf('0448'));

        expect(two.review.alwaysReview, isTrue);
        expect(two.review.reasons, [AdminEventReviewReasonsItem.twoPerson]);
        expect(two.state, EventState.underReview);
        expect(gender.review.alwaysReview, isTrue);
        expect(gender.review.reasons, [
          AdminEventReviewReasonsItem.genderRestricted,
          AdminEventReviewReasonsItem.stopWordAmbiguous,
        ]);
      },
    );

    test('an auto-approved event is published and flagged', () async {
      final response = await review.getEventReview(_eventOf('0447'));

      expect(response.state, EventState.published);
      expect(response.review.postReviewFlagged, isTrue);
      expect(response.review.alwaysReview, isFalse);
    });

    test('an unknown event is not found', () async {
      await expectStatus(
        review.getEventReview('nope'),
        404,
        'EVENT_NOT_FOUND',
      );
    });
  });

  group('a decision', () {
    test(
      'approve needs no rule; the case is decided and leaves the queue',
      () async {
        expect(await queueNumbers(), contains('C-2026-0445'));

        final action = await actions.createAction(
          _decision(AdminReportActionType.approveEvent),
        );

        expect(action.actionType, AdminReportActionType.approveEvent);
        expect(action.reviewRound, 1);
        expect(action.ruleCode, isNull);
        final detail = await cases.getCase('case-C-2026-0445');
        expect(detail.status, AdminReportCaseStatus.decided);
        expect(
          detail.actions.single.actionType,
          AdminReportActionType.approveEvent,
        );
        final after = await review.getEventReview(_eventOf('0445'));
        expect(after.state, EventState.published);
        expect(after.review.postReviewFlagged, isFalse);
        expect(await queueNumbers(), isNot(contains('C-2026-0445')));
      },
    );

    test(
      'decline needs a rule and a reason and returns the event to draft',
      () async {
        await expectStatus(
          actions.createAction(_decision(AdminReportActionType.declineEvent)),
          422,
          'ADMIN_REPORT_RULE_REQUIRED',
        );

        await actions.createAction(
          _decision(
            AdminReportActionType.declineEvent,
            rule: 'P19',
            reason: 'Dating event',
          ),
        );

        expect(
          (await review.getEventReview(_eventOf('0445'))).state,
          EventState.draft,
        );
        expect(
          (await cases.getCase('case-C-2026-0445')).status,
          AdminReportCaseStatus.decided,
        );
      },
    );

    test('a decision without a review round is not valid', () async {
      await expectStatus(
        actions.createAction(
          _decision(AdminReportActionType.approveEvent, round: null),
        ),
        422,
        'VALIDATION_ERROR',
      );
    });

    test('another round or state is a conflict', () async {
      await expectStatus(
        actions.createAction(
          _decision(AdminReportActionType.approveEvent, round: 2),
        ),
        409,
        'ADMIN_REPORT_TARGET_STATE_CONFLICT',
      );
      await expectStatus(
        actions.createAction(
          _decision(
            AdminReportActionType.approveEvent,
            expected: EventState.published,
          ),
        ),
        409,
        'ADMIN_REPORT_TARGET_STATE_CONFLICT',
      );
    });

    test('an event decided once cannot be decided again', () async {
      await actions.createAction(_decision(AdminReportActionType.approveEvent));

      await expectStatus(
        actions.createAction(
          _decision(AdminReportActionType.approveEvent),
        ),
        409,
        'ADMIN_REPORT_TARGET_STATE_CONFLICT',
      );
    });

    test(
      'an event that auto-approves while it is read is a conflict',
      () async {
        final first = await review.getEventReview(_eventOf('0449'));
        expect(first.state, EventState.underReview);

        await expectStatus(
          actions.createAction(
            _decision(AdminReportActionType.approveEvent, number: '0449'),
          ),
          409,
          'ADMIN_REPORT_TARGET_STATE_CONFLICT',
        );

        final second = await review.getEventReview(_eventOf('0449'));
        expect(second.state, EventState.published);
        expect(second.review.postReviewFlagged, isTrue);
        expect(await queueNumbers(), contains('C-2026-0449'));
      },
    );

    test(
      'keeping an auto-approved event published closes its review',
      () async {
        final action = await actions.createAction(
          _decision(
            AdminReportActionType.approveEvent,
            number: '0447',
            expected: EventState.published,
          ),
        );

        expect(action.actionType, AdminReportActionType.approveEvent);
        expect(
          (await review.getEventReview(_eventOf('0447')))
              .review
              .postReviewFlagged,
          isFalse,
        );
        expect(await queueNumbers(), isNot(contains('C-2026-0447')));
      },
    );

    test('another action on a flagged event expects it published', () async {
      final action = await actions.createAction(
        _decision(
          AdminReportActionType.hideContent,
          number: '0447',
          expected: EventState.published,
          rule: 'P6',
          reason: 'Fraud',
        ),
      );

      expect(action.actionType, AdminReportActionType.hideContent);
    });

    test('only an event review case can be decided', () async {
      await expectStatus(
        actions.createAction(
          _decision(
            AdminReportActionType.approveEvent,
            number: '0412',
            expected: EventState.published,
          ),
        ),
        422,
        'ADMIN_REPORT_TARGET_TYPE_MISMATCH',
      );
    });
  });

  test('the snapshot says published for a flagged case', () async {
    final pending = await cases.getCase('case-C-2026-0445');
    final flagged = await cases.getCase('case-C-2026-0447');

    expect(pending.target.snapshot?.payload['state'], 'under_review');
    expect(flagged.target.snapshot?.payload['state'], 'published');
  });
}
