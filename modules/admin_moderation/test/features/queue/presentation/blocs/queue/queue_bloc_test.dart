import 'dart:async';

import 'package:admin_moderation/src/features/queue/domain/entities/queue_filter.dart';
import 'package:admin_moderation/src/features/queue/domain/usecases/get_queue_use_case.dart';
import 'package:admin_moderation/src/features/queue/presentation/blocs/queue/queue_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/queue_fixtures.dart';

class _MockUseCase extends Mock implements GetQueueUseCase {}

void main() {
  late _MockUseCase useCase;
  final first = queuePage([queueItem('1')], totalPages: 2, totalItems: 21);

  setUpAll(
    () => registerFallbackValue(const GetQueueParams(filter: QueueFilter.none)),
  );

  setUp(() {
    useCase = _MockUseCase();
    when(() => useCase(any())).thenAnswer((_) async => Right(first));
  });

  QueueBloc build() => QueueBloc(useCase, now: () => fixtureNow);

  blocTest<QueueBloc, QueueState>(
    'started loads the first page',
    build: build,
    act: (bloc) => bloc.add(const QueueStartedEvent()),
    expect: () => [
      isA<QueueState>().having((s) => s.status.isLoading, 'loading', isTrue),
      isA<QueueState>()
          .having((s) => s.status.isSuccess, 'success', isTrue)
          .having((s) => s.items, 'items', first.items)
          .having((s) => s.totalPages, 'pages', 2)
          .having((s) => s.loadedAt, 'loadedAt', fixtureNow),
    ],
    verify: (_) => verify(
      () => useCase(const GetQueueParams(filter: QueueFilter.none)),
    ).called(1),
  );

  blocTest<QueueBloc, QueueState>(
    'a new filter goes back to page 1 and clears the rows',
    build: build,
    seed: () => QueueState(
      items: first.items,
      page: 2,
      totalPages: 2,
      status: const StateStatus.success(),
    ),
    act: (bloc) =>
        bloc.add(const QueueFilterChangedEvent(QueueFilter(overdueOnly: true))),
    expect: () => [
      isA<QueueState>()
          .having((s) => s.items, 'items', isEmpty)
          .having((s) => s.page, 'page', 1)
          .having((s) => s.filter.overdueOnly, 'overdue', isTrue),
      isA<QueueState>().having((s) => s.items, 'items', first.items),
    ],
    verify: (_) => verify(
      () => useCase(
        const GetQueueParams(filter: QueueFilter(overdueOnly: true)),
      ),
    ).called(1),
  );

  blocTest<QueueBloc, QueueState>(
    'applying the filter already in force does nothing',
    build: build,
    seed: () => QueueState(
      items: first.items,
      page: 2,
      totalPages: 2,
      filter: const QueueFilter(overdueOnly: true),
      status: const StateStatus.success(),
    ),
    act: (bloc) =>
        bloc.add(const QueueFilterChangedEvent(QueueFilter(overdueOnly: true))),
    expect: () => <QueueState>[],
    verify: (_) => verifyNever(() => useCase(any())),
  );

  blocTest<QueueBloc, QueueState>(
    'a page change keeps the rows while it loads',
    build: build,
    seed: () => QueueState(items: first.items, totalPages: 2),
    act: (bloc) => bloc.add(const QueuePageChangedEvent(2)),
    expect: () => [
      isA<QueueState>()
          .having((s) => s.items, 'items', first.items)
          .having((s) => s.page, 'page', 2)
          .having((s) => s.status.isLoading, 'loading', isTrue),
      isA<QueueState>().having((s) => s.status.isSuccess, 'success', isTrue),
    ],
  );

  blocTest<QueueBloc, QueueState>(
    'a failure is kept in the state',
    build: () {
      when(() => useCase(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );
      return build();
    },
    act: (bloc) => bloc.add(const QueueStartedEvent()),
    expect: () => [
      isA<QueueState>().having((s) => s.status.isLoading, 'loading', isTrue),
      isA<QueueState>().having(
        (s) => s.failure,
        'failure',
        isA<NoConnectionFailure>(),
      ),
    ],
  );

  test('an older answer never replaces a newer one', () async {
    final slow = Completer<Either<Failure, dynamic>>();
    var call = 0;
    when(() => useCase(any())).thenAnswer((_) {
      call++;
      if (call == 1) {
        return slow.future.then((_) => Right(queuePage([queueItem('old')])));
      }
      return Future.value(Right(queuePage([queueItem('new')])));
    });
    final bloc = build()
      ..add(const QueueStartedEvent())
      ..add(const QueueRefreshedEvent());
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    slow.complete(const Right(null));
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.items.single.title, 'Title new');
    await bloc.close();
  });
}
