import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:client_feed/src/common/feed_mode/domain/repositories/feed_mode_repository.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/domain/repositories/feed_filters_repository.dart';
import 'package:client_feed/src/common/session/domain/repositories/session_status_repository.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_page.dart';
import 'package:client_feed/src/features/feed/domain/failures/feed_rate_limited_failure.dart';
import 'package:client_feed/src/features/feed/domain/repositories/feed_repository.dart';
import 'package:client_feed/src/features/feed/domain/usecases/load_feed_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../support/feed_fixtures.dart';

class _MockRepository extends Mock implements FeedRepository {}

class _MockTokens extends Mock implements SessionStatusRepository {}

class _MockChoices extends Mock implements GuestChoicesStore {}

class _MockModes extends Mock implements FeedModeRepository {}

class _MockFilters extends Mock implements FeedFiltersRepository {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

void main() {
  late _MockRepository repository;
  late _MockTokens tokens;
  late _MockChoices choices;
  late _MockModes modes;
  late _MockFilters filters;
  late _MockAnalyticsProvider analytics;
  late LoadFeedUseCase useCase;

  setUpAll(() {
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
    registerFallbackValue(const FeedQuery());
  });

  setUp(() {
    repository = _MockRepository();
    tokens = _MockTokens();
    choices = _MockChoices();
    modes = _MockModes();
    filters = _MockFilters();
    when(() => filters.read())
        .thenAnswer((_) async => const Right(FeedFilters.empty));
    when(
      () => modes.readGuestMode(),
    ).thenAnswer((_) async => const Right(FeedMode.personalized));
    analytics = _MockAnalyticsProvider();
    when(() => analytics.track(any())).thenAnswer((_) async {});
    Analytics.initialize([analytics]);
    when(() => tokens.isSignedIn()).thenAnswer((_) async => const Right(false));
    when(() => choices.read()).thenAnswer(
      (_) async =>
          const Right(GuestChoices(cityId: 'city-1', interestIds: ['i-1'])),
    );
    useCase = LoadFeedUseCase(repository, tokens, choices, modes, filters);
  });

  void answer(Either<Failure, FeedPage> result) => when(
    () => repository.loadFeed(
      page: any(named: 'page'),
      cityId: any(named: 'cityId'),
      mode: any(named: 'mode'),
      rankingInterestIds: any(named: 'rankingInterestIds'),
      query: any(named: 'query'),
    ),
  ).thenAnswer((_) async => result);

  test('a guest sends the city and interests kept on the device', () async {
    answer(Right(feedPage([feedCard()])));

    final result = await useCase(const LoadFeedParams(page: 2));

    expect(result.isRight(), isTrue);
    verify(
      () => repository.loadFeed(
        page: 2,
        cityId: 'city-1',
        mode: FeedMode.personalized,
        rankingInterestIds: const ['i-1'],
      ),
    ).called(1);
    verifyNever(() => analytics.track(any()));
  });

  test('a signed-in user sends neither', () async {
    when(() => tokens.isSignedIn()).thenAnswer((_) async => const Right(true));
    answer(Right(feedPage([feedCard()])));

    await useCase(const LoadFeedParams());

    verify(() => repository.loadFeed(page: 1)).called(1);
    verifyNever(() => choices.read());
    verifyNever(() => modes.readGuestMode());
  });

  test(
    'a guest in the non-personalized mode sends it and no interests',
    () async {
      when(
        () => modes.readGuestMode(),
      ).thenAnswer((_) async => const Right(FeedMode.nonPersonalized));
      answer(Right(feedPage([feedCard()])));

      await useCase(const LoadFeedParams());

      verify(
        () => repository.loadFeed(
          page: 1,
          cityId: 'city-1',
          mode: FeedMode.nonPersonalized,
        ),
      ).called(1);
    },
  );

  test('the filters of the device go with the page and win the city', () async {
    when(() => filters.read()).thenAnswer(
      (_) async => const Right(
        FeedFilters(
          cityId: 'city-2',
          categoryIds: ['c-1'],
          languages: ['ru'],
          hasFreeSeats: true,
        ),
      ),
    );
    answer(Right(feedPage([feedCard()])));

    await useCase(const LoadFeedParams());

    verify(
      () => repository.loadFeed(
        page: 1,
        cityId: 'city-2',
        mode: FeedMode.personalized,
        rankingInterestIds: const ['i-1'],
        query: const FeedQuery(
          categoryIds: ['c-1'],
          languages: ['ru'],
          hasFreeSeats: true,
        ),
      ),
    ).called(1);
  });

  test('a signed-in user sends the filter city only when chosen', () async {
    when(() => tokens.isSignedIn()).thenAnswer((_) async => const Right(true));
    when(
      () => filters.read(),
    ).thenAnswer((_) async => const Right(FeedFilters(cityId: 'city-2')));
    answer(Right(feedPage([feedCard()])));

    await useCase(const LoadFeedParams());

    verify(
      () => repository.loadFeed(
        page: 1,
        cityId: 'city-2',
      ),
    ).called(1);
  });

  test('offline with filters never shows the unfiltered cache', () async {
    when(
      () => filters.read(),
    ).thenAnswer((_) async => const Right(FeedFilters(hasFreeSeats: true)));
    answer(const Left(NoConnectionFailure(source: 'test')));

    final result = await useCase(const LoadFeedParams());

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<NoConnectionFailure>(),
    );
    verifyNever(
      () => repository.readCachedFeed(
        cityId: any(named: 'cityId'),
        mode: any(named: 'mode'),
      ),
    );
  });

  test('offline reads the cache of the same mode', () async {
    when(
      () => modes.readGuestMode(),
    ).thenAnswer((_) async => const Right(FeedMode.nonPersonalized));
    answer(const Left(NoConnectionFailure(source: 'test')));
    when(
      () => repository.readCachedFeed(
        cityId: 'city-1',
        mode: FeedMode.nonPersonalized,
      ),
    ).thenAnswer((_) async => Right(feedPage([feedCard()])));

    final result = await useCase(const LoadFeedParams());

    expect(result.getOrElse(() => throw StateError('left')).fromCache, isTrue);
  });

  test('offline on the first page returns the cached page, marked', () async {
    answer(const Left(NoConnectionFailure(source: 'test')));
    when(
      () => repository.readCachedFeed(
        cityId: 'city-1',
        mode: FeedMode.personalized,
      ),
    ).thenAnswer((_) async => Right(feedPage([feedCard()], hasNext: true)));

    final result = await useCase(const LoadFeedParams());

    final page = result.getOrElse(() => throw StateError('left'));
    expect(page.fromCache, isTrue);
    expect(page.events, [feedCard()]);
    expect(page.hasNext, isTrue);
    verifyNever(() => analytics.track(any()));
  });

  test('offline without a cache is the failure, tracked once', () async {
    answer(const Left(NoConnectionFailure(source: 'test')));
    when(
      () => repository.readCachedFeed(
        cityId: any(named: 'cityId'),
        mode: any(named: 'mode'),
      ),
    ).thenAnswer((_) async => const Right(null));

    final result = await useCase(const LoadFeedParams());

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<NoConnectionFailure>(),
    );
    final event =
        verify(() => analytics.track(captureAny())).captured.single
            as AnalyticsEvent;
    expect(event.name, 'feed_load_usecase_failure');
    expect(event.properties.toString(), isNot(contains('city-1')));
  });

  test('offline on a later page never reads the cache', () async {
    answer(const Left(NoConnectionFailure(source: 'test')));

    await useCase(const LoadFeedParams(page: 2));

    verifyNever(
      () => repository.readCachedFeed(
        cityId: any(named: 'cityId'),
        mode: any(named: 'mode'),
      ),
    );
  });

  test('a rate limit is returned as it is', () async {
    answer(const Left(FeedRateLimitedFailure(source: 'test')));

    final result = await useCase(const LoadFeedParams());

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<FeedRateLimitedFailure>(),
    );
  });

  test('a throwing collaborator becomes an UnknownFailure', () async {
    when(() => tokens.isSignedIn())
        .thenAnswer((_) async => const Left(UnknownFailure(source: 'test')));

    final result = await useCase(const LoadFeedParams());

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<UnknownFailure>(),
    );
  });
}
