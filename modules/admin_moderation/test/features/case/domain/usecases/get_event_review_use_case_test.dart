import 'package:admin_moderation/src/common/domain/entities/event_review_reason.dart';
import 'package:admin_moderation/src/features/case/domain/entities/event_review.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/event_review_repository.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/get_event_review_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/event_review_fixtures.dart';

class _MockRepository extends Mock implements EventReviewRepository {}

void main() {
  late _MockRepository repository;
  late GetEventReviewUseCase useCase;

  setUp(() {
    repository = _MockRepository();
    useCase = GetEventReviewUseCase(repository);
  });

  test('reads the review of the event from the repository', () async {
    final review = eventReview(
      reasons: const [EventReviewReason.twoPerson],
      alwaysReview: true,
    );
    when(
      () => repository.getReview('event-1'),
    ).thenAnswer((_) async => Right(review));

    final result = await useCase(const GetEventReviewParams('event-1'));

    expect(result, Right<Failure, EventReview>(review));
    verify(() => repository.getReview('event-1')).called(1);
  });

  test('a failure comes back as it is', () async {
    const failure = UnknownFailure(source: 'test');
    when(
      () => repository.getReview(any()),
    ).thenAnswer((_) async => const Left(failure));

    final result = await useCase(const GetEventReviewParams('event-1'));

    expect(result, const Left<Failure, EventReview>(failure));
  });
}
