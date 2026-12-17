import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/src/features/age_reviews/domain/entities/age_review.dart';
import 'package:admin_moderation/src/features/age_reviews/domain/repositories/age_review_repository.dart';
import 'package:admin_moderation/src/features/age_reviews/domain/usecases/decide_age_review_use_case.dart';
import 'package:admin_moderation/src/features/age_reviews/domain/usecases/list_age_reviews_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/age_review_fixtures.dart';

class _MockReviews extends Mock implements AgeReviewRepository {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

AdminCurrentStaff _staff(AdminStaffRole role) => AdminCurrentStaff(
  userId: 'staff-1',
  email: 'm@example.test',
  displayName: 'M',
  role: role,
);

String? _code(Either<Failure, Object?> result) => result.fold(
  (failure) => failure is AdminApiFailure ? failure.errorCode : null,
  (_) => null,
);

AgeReviewDecisionRequest _request({
  AgeReviewDecision decision = AgeReviewDecision.allowed,
  String note = '  Documents match the second date.  ',
}) => AgeReviewDecisionRequest(
  reviewId: 'age-review-1',
  decision: decision,
  note: note,
);

void main() {
  late _MockReviews reviews;
  late _MockSession session;

  setUpAll(() {
    registerFallbackValue(_request());
  });

  setUp(() {
    reviews = _MockReviews();
    session = _MockSession();
    when(() => session.currentStaff)
        .thenReturn(_staff(AdminStaffRole.moderator));
    when(
      () => reviews.decide(any()),
    ).thenAnswer((_) async => Right(ageReview()));
  });

  group('ListAgeReviewsUseCase', () {
    setUp(() {
      when(
        () => reviews.list(
          page: any(named: 'page'),
          status: any(named: 'status'),
        ),
      ).thenAnswer((_) async => Right(ageReviewPage([ageReview()])));
    });

    test('Support may read but not decide', () async {
      when(() => session.currentStaff)
          .thenReturn(_staff(AdminStaffRole.support));

      final result = await ListAgeReviewsUseCase(reviews, session)(
        const ListAgeReviewsParams(),
      );

      expect(result.fold((_) => null, (p) => p.canDecide), isFalse);
    });

    test('a moderator may decide', () async {
      final result = await ListAgeReviewsUseCase(reviews, session)(
        const ListAgeReviewsParams(status: AgeReviewStatus.open),
      );

      expect(result.fold((_) => null, (p) => p.canDecide), isTrue);
      verify(
        () => reviews.list(page: 1, status: AgeReviewStatus.open),
      ).called(1);
    });

    test('a page below 1 reads the first', () async {
      await ListAgeReviewsUseCase(reviews, session)(
        const ListAgeReviewsParams(page: 0),
      );
      verify(() => reviews.list(page: 1)).called(1);
    });

    test('a 403 comes back as a failure', () async {
      when(
        () => reviews.list(
          page: any(named: 'page'),
          status: any(named: 'status'),
        ),
      ).thenAnswer(
        (_) async => const Left(
          AdminApiFailure(
            source: 'test',
            statusCode: 403,
            errorCode: 'FORBIDDEN',
            details: FailureDetails(statusCode: 403),
          ),
        ),
      );

      final result = await ListAgeReviewsUseCase(reviews, session)(
        const ListAgeReviewsParams(),
      );

      expect(_code(result), 'FORBIDDEN');
    });
  });

  group('DecideAgeReviewUseCase', () {
    test('both decisions are sent with the trimmed note', () async {
      for (final decision in AgeReviewDecision.values) {
        clearInteractions(reviews);
        final result = await DecideAgeReviewUseCase(reviews, session)(
          _request(decision: decision),
        );

        expect(result.isRight(), isTrue);
        final sent =
            verify(() => reviews.decide(captureAny())).captured.single
                as AgeReviewDecisionRequest;
        expect(sent.decision, decision);
        expect(sent.note, 'Documents match the second date.');
        expect(sent.reviewId, 'age-review-1');
      }
    });

    test('Support is forbidden and makes no request', () async {
      when(() => session.currentStaff)
          .thenReturn(_staff(AdminStaffRole.support));

      final result = await DecideAgeReviewUseCase(reviews, session)(_request());

      expect(_code(result), 'FORBIDDEN');
      verifyNever(() => reviews.decide(any()));
    });

    test('nobody signed in makes no request', () async {
      when(() => session.currentStaff).thenReturn(null);

      final result = await DecideAgeReviewUseCase(reviews, session)(_request());

      expect(result.isLeft(), isTrue);
      verifyNever(() => reviews.decide(any()));
    });

    test('a note under 5 or over 500 characters is refused', () async {
      for (final note in ['', '   ', 'abcd', 'x' * 501]) {
        final result = await DecideAgeReviewUseCase(reviews, session)(
          _request(note: note),
        );
        expect(_code(result), 'VALIDATION_ERROR', reason: note);
      }
      verifyNever(() => reviews.decide(any()));
    });

    test(
      'a decision that was made meanwhile is returned as the server says',
      () async {
        when(() => reviews.decide(any())).thenAnswer(
          (_) async => const Left(
            AdminApiFailure(
              source: 'test',
              statusCode: 409,
              errorCode: 'ADMIN_AGE_REVIEW_ALREADY_DECIDED',
              details: FailureDetails(statusCode: 409),
            ),
          ),
        );

        final result = await DecideAgeReviewUseCase(reviews, session)(
          _request(),
        );

        expect(_code(result), 'ADMIN_AGE_REVIEW_ALREADY_DECIDED');
      },
    );
  });
}
