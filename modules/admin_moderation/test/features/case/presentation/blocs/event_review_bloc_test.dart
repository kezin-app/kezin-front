import 'package:admin_moderation/src/features/case/domain/entities/event_review.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/get_event_review_use_case.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/event_review/event_review_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/event_review_fixtures.dart';

class _MockGet extends Mock implements GetEventReviewUseCase {}

void main() {
  late _MockGet get;

  setUpAll(() => registerFallbackValue(const GetEventReviewParams('x')));
  setUp(() => get = _MockGet());

  blocTest<EventReviewBloc, EventReviewState>(
    'loads the review of the event',
    setUp: () => when(
      () => get(any()),
    ).thenAnswer((_) async => Right(eventReview(eventId: 'event-1'))),
    build: () => EventReviewBloc(get),
    act: (bloc) => bloc.add(const EventReviewStartedEvent('event-1')),
    expect: () => [
      isA<EventReviewState>()
          .having((s) => s.status.isLoading, 'loading', isTrue)
          .having((s) => s.review, 'review', isNull),
      isA<EventReviewState>()
          .having((s) => s.status, 'status', isA<SuccessStateStatus>())
          .having((s) => s.review?.eventId, 'event', 'event-1'),
    ],
    verify: (_) =>
        verify(() => get(const GetEventReviewParams('event-1'))).called(1),
  );

  blocTest<EventReviewBloc, EventReviewState>(
    'a failure is held and the review on screen stays',
    setUp: () {
      var calls = 0;
      when(() => get(any())).thenAnswer((_) async {
        calls++;
        return calls == 1
            ? Right(eventReview())
            : const Left(UnknownFailure(source: 'test'));
      });
    },
    build: () => EventReviewBloc(get),
    act: (bloc) async {
      bloc.add(const EventReviewStartedEvent('event-1'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const EventReviewRefreshedEvent());
    },
    expect: () => [
      isA<EventReviewState>().having((s) => s.status.isLoading, 'l', isTrue),
      isA<EventReviewState>().having((s) => s.review, 'review', isNotNull),
      isA<EventReviewState>()
          .having((s) => s.status.isLoading, 'loading', isTrue)
          .having((s) => s.review, 'review', isA<EventReview>()),
      isA<EventReviewState>()
          .having((s) => s.failure, 'failure', isNotNull)
          .having((s) => s.review, 'review', isA<EventReview>()),
    ],
  );

  blocTest<EventReviewBloc, EventReviewState>(
    'a refresh before the first load does nothing',
    build: () => EventReviewBloc(get),
    act: (bloc) => bloc.add(const EventReviewRefreshedEvent()),
    expect: () => <EventReviewState>[],
  );
}
