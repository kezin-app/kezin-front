import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/failures/event_not_found_failure.dart';
import 'package:client_events/src/features/event_page/domain/repositories/event_page_repository.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_event_page_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/event_page_fixtures.dart';

class _MockRepository extends Mock implements EventPageRepository {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

void main() {
  late _MockRepository repository;
  late _MockAnalyticsProvider analytics;
  late GetEventPageUseCase useCase;

  setUpAll(() => registerFallbackValue(const AnalyticsEvent(name: 'fallback')));

  setUp(() {
    repository = _MockRepository();
    analytics = _MockAnalyticsProvider();
    when(() => analytics.track(any())).thenAnswer((_) async {});
    Analytics.initialize([analytics]);
    useCase = GetEventPageUseCase(repository);
  });

  test('returns the event and tracks nothing', () async {
    when(() => repository.getEvent('e-1')).thenAnswer(
      (_) async => Right<Failure, EventPageDetail>(eventDetail()),
    );

    final result = await useCase(const GetEventPageParams('e-1'));

    expect(result, Right<Failure, EventPageDetail>(eventDetail()));
    verifyNever(() => analytics.track(any()));
  });

  test('an unknown event is an answer, not tracked', () async {
    const failure = EventNotFoundFailure(source: 'test');
    when(() => repository.getEvent('e-1')).thenAnswer(
      (_) async => const Left<Failure, EventPageDetail>(failure),
    );

    final result = await useCase(const GetEventPageParams('e-1'));

    expect(result, const Left<Failure, EventPageDetail>(failure));
    verifyNever(() => analytics.track(any()));
  });

  test('another failure is tracked once without the id or values', () async {
    const failure = NoConnectionFailure(source: 'test');
    when(() => repository.getEvent('e-1')).thenAnswer(
      (_) async => const Left<Failure, EventPageDetail>(failure),
    );

    await useCase(const GetEventPageParams('e-1'));
    await Future<void>.delayed(Duration.zero);

    final event =
        verify(() => analytics.track(captureAny())).captured.single
            as AnalyticsEvent;
    expect(event.name, 'event_page_get_usecase_failure');
    expect(event.properties.toString(), isNot(contains('e-1')));
  });

  test('a throwing repository becomes an UnknownFailure', () async {
    when(() => repository.getEvent('e-1')).thenThrow(StateError('boom'));

    final result = await useCase(const GetEventPageParams('e-1'));

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<UnknownFailure>(),
    );
  });
}
