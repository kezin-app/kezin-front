import 'dart:async';

import 'package:client_feed/src/features/feed/domain/entities/feed_page.dart';
import 'package:client_feed/src/features/feed/domain/usecases/load_feed_use_case.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed/feed_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/feed_fixtures.dart';

class _MockUseCase extends Mock implements LoadFeedUseCase {}

void main() {
  late _MockUseCase useCase;

  setUpAll(() => registerFallbackValue(const LoadFeedParams()));

  setUp(() => useCase = _MockUseCase());

  FeedBloc build() {
    final bloc = FeedBloc(useCase);
    addTearDown(bloc.close);
    return bloc;
  }

  void answer(int page, Either<Failure, FeedPage> result) =>
      when(() => useCase(LoadFeedParams(page: page))).thenAnswer(
        (_) async => result,
      );

  test('start loads page 1: loading, then the cards', () async {
    answer(1, Right(feedPage([feedCard()], hasNext: true)));
    final bloc = build();
    final states = <FeedState>[];
    bloc.stream.listen(states.add);

    bloc.add(const FeedEvent.started());
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    expect(states.first.status.isLoading, isTrue);
    expect(bloc.state.events, [feedCard()]);
    expect(bloc.state.hasNext, isTrue);
    expect(bloc.state.page, 1);
  });

  test('the next page appends and skips a card it already has', () async {
    answer(1, Right(feedPage([feedCard()], hasNext: true)));
    answer(
      2,
      Right(feedPage([feedCard(), feedCard(id: 'e-2')], page: 2)),
    );
    final bloc = build()..add(const FeedEvent.started());
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    bloc.add(const FeedEvent.nextPageRequested());
    await bloc.stream.firstWhere((s) => s.page == 2 && !s.isLoadingMore);

    expect(bloc.state.events.map((e) => e.eventId), ['e-1', 'e-2']);
    expect(bloc.state.hasNext, isFalse);
  });

  test('the next page is not asked at the end of the feed', () async {
    answer(1, Right(feedPage([feedCard()])));
    final bloc = build()..add(const FeedEvent.started());
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    bloc.add(const FeedEvent.nextPageRequested());
    await Future<void>.delayed(Duration.zero);

    verifyNever(() => useCase(const LoadFeedParams(page: 2)));
  });

  test('a failed next page keeps the cards; asking again retries', () async {
    answer(1, Right(feedPage([feedCard()], hasNext: true)));
    answer(2, const Left(NoConnectionFailure(source: 'test')));
    final bloc = build()..add(const FeedEvent.started());
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    bloc.add(const FeedEvent.nextPageRequested());
    await bloc.stream.firstWhere((s) => s.loadMoreFailure != null);
    expect(bloc.state.events, hasLength(1));
    expect(bloc.state.isLoadingMore, isFalse);

    answer(2, Right(feedPage([feedCard(id: 'e-2')], page: 2)));
    bloc.add(const FeedEvent.nextPageRequested());
    await bloc.stream.firstWhere((s) => s.page == 2 && !s.isLoadingMore);

    expect(bloc.state.events, hasLength(2));
    expect(bloc.state.loadMoreFailure, isNull);
  });

  test('a failed first page shows the error and Retry reloads', () async {
    answer(1, const Left(NoConnectionFailure(source: 'test')));
    final bloc = build()..add(const FeedEvent.started());
    await bloc.stream.firstWhere((s) => s.status.isError);
    expect(bloc.state.events, isEmpty);

    answer(1, Right(feedPage([feedCard()])));
    bloc.add(const FeedEvent.retried());
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    expect(bloc.state.events, [feedCard()]);
  });

  test('a cached first page is marked', () async {
    answer(1, Right(feedPage([feedCard()], fromCache: true)));
    final bloc = build()..add(const FeedEvent.started());
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    expect(bloc.state.fromCache, isTrue);
  });

  test('refresh replaces the list and clears the offline mark', () async {
    answer(1, Right(feedPage([feedCard()], fromCache: true)));
    final bloc = build()..add(const FeedEvent.started());
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    answer(1, Right(feedPage([feedCard(id: 'e-9')])));
    bloc.add(const FeedEvent.refreshed());
    await bloc.stream.firstWhere((s) => !s.isRefreshing && !s.fromCache);

    expect(bloc.state.events.map((e) => e.eventId), ['e-9']);
  });

  test('a failed refresh keeps the list and says so', () async {
    answer(1, Right(feedPage([feedCard()])));
    final bloc = build()..add(const FeedEvent.started());
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    answer(1, const Left(NoConnectionFailure(source: 'test')));
    bloc.add(const FeedEvent.refreshed());
    await bloc.stream.firstWhere((s) => s.refreshFailure != null);

    expect(bloc.state.events, [feedCard()]);
    expect(bloc.state.isRefreshing, isFalse);
  });

  test('a second request while one runs is dropped', () async {
    final completer = Completer<Either<Failure, FeedPage>>();
    when(() => useCase(any())).thenAnswer((_) => completer.future);
    final bloc = build()
      ..add(const FeedEvent.started())
      ..add(const FeedEvent.retried());
    await Future<void>.delayed(Duration.zero);
    completer.complete(Right(feedPage([feedCard()])));
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    verify(() => useCase(any())).called(1);
  });

  group('the interface language changed (BRQ-14 AC2)', () {
    test('the first page loads again and the list stays meanwhile', () async {
      answer(1, Right(feedPage([feedCard()])));
      final bloc = build()..add(const FeedEvent.started());
      await bloc.stream.firstWhere((s) => s.status.isSuccess);

      final answerInRussian = Completer<Either<Failure, FeedPage>>();
      when(() => useCase(any())).thenAnswer((_) => answerInRussian.future);
      bloc.add(const FeedEvent.languageChanged());
      await pumpEventQueue();
      expect(bloc.state.events, [feedCard()]);

      answerInRussian.complete(Right(feedPage([feedCard(id: 'ru')])));
      await pumpEventQueue();
      expect(bloc.state.events, [feedCard(id: 'ru')]);
      expect(bloc.state.isRefreshing, isFalse);
    });

    test('it is not dropped while a load runs, whose answer is', () async {
      final old = Completer<Either<Failure, FeedPage>>();
      when(() => useCase(any())).thenAnswer((_) => old.future);
      final bloc = build()..add(const FeedEvent.started());
      await pumpEventQueue();

      answer(1, Right(feedPage([feedCard(id: 'ru')])));
      bloc.add(const FeedEvent.languageChanged());
      await pumpEventQueue();
      old.complete(Right(feedPage([feedCard(id: 'en')])));
      await pumpEventQueue();

      expect(bloc.state.events, [feedCard(id: 'ru')]);
    });

    test('a next page in the old language is not appended', () async {
      answer(1, Right(feedPage([feedCard()], hasNext: true)));
      final bloc = build()..add(const FeedEvent.started());
      await bloc.stream.firstWhere((s) => s.status.isSuccess);
      final old = Completer<Either<Failure, FeedPage>>();
      when(() => useCase(const LoadFeedParams(page: 2)))
          .thenAnswer((_) => old.future);
      bloc.add(const FeedEvent.nextPageRequested());
      await pumpEventQueue();

      answer(1, const Left(NoConnectionFailure(source: 'test')));
      bloc.add(const FeedEvent.languageChanged());
      await pumpEventQueue();
      old.complete(Right(feedPage([feedCard(id: 'en')], page: 2)));
      await pumpEventQueue();

      expect(bloc.state.events, [feedCard()]);
      expect(bloc.state.isLoadingMore, isFalse);
      expect(bloc.state.refreshFailure, isA<NoConnectionFailure>());
    });
  });

  test('a new viewer loads the first page again and discards the old '
      'answer', () async {
    final guestAnswer = Completer<Either<Failure, FeedPage>>();
    when(
      () => useCase(const LoadFeedParams()),
    ).thenAnswer((_) => guestAnswer.future);
    final bloc = build()..add(const FeedEvent.started());
    await Future<void>.delayed(Duration.zero);

    answer(1, Right(feedPage([feedCard(id: 'e-member')])));
    bloc.add(const FeedEvent.viewerChanged());
    await bloc.stream.firstWhere((s) => s.status.isSuccess);
    guestAnswer.complete(Right(feedPage([feedCard(id: 'e-guest')])));
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.events.map((e) => e.eventId), ['e-member']);
  });
}
