import 'package:client_events/src/features/event_page/domain/repositories/participation_repository.dart';
import 'package:client_events/src/features/event_page/domain/services/use_case_join_request_canceller.dart';
import 'package:client_events/src/features/event_page/domain/usecases/cancel_join_request_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/event_page_fixtures.dart';

class _MockRepository extends Mock implements ParticipationRepository {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

void main() {
  late _MockRepository repository;
  late _MockAnalyticsProvider analytics;
  late List<AnalyticsEvent> tracked;
  late UseCaseJoinRequestCanceller canceller;

  setUpAll(() {
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
  });

  setUp(() {
    repository = _MockRepository();
    analytics = _MockAnalyticsProvider();
    tracked = [];
    when(() => analytics.track(any())).thenAnswer((invocation) async {
      tracked.add(invocation.positionalArguments.first as AnalyticsEvent);
    });
    Analytics.initialize([analytics]);
    canceller = UseCaseJoinRequestCanceller(
      CancelJoinRequestUseCase(repository),
    );
  });

  test('cancels the pending request of the event', () async {
    when(() => repository.cancelJoinRequest(any())).thenAnswer(
      (_) async => Right(myParticipation()),
    );

    final result = await canceller.cancel('e-1');

    expect(result, const Right<Failure, Unit>(unit));
    verify(() => repository.cancelJoinRequest('e-1')).called(1);
    expect(tracked, isEmpty);
  });

  test('a failure comes back as it is and is tracked once', () async {
    const failure = NoConnectionFailure(source: 't');
    when(
      () => repository.cancelJoinRequest(any()),
    ).thenAnswer((_) async => const Left(failure));

    final result = await canceller.cancel('e-1');

    expect(result, const Left<Failure, Unit>(failure));
    expect(tracked, hasLength(1));
  });
}
