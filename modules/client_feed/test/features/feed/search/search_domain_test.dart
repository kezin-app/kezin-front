import 'dart:convert';

import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/domain/repositories/feed_filters_repository.dart';
import 'package:client_feed/src/common/session/domain/repositories/session_status_repository.dart';
import 'package:client_feed/src/common/session/domain/usecases/read_guest_city_use_case.dart';
import 'package:client_feed/src/features/feed/data/repositories/recent_searches_repository_impl.dart';
import 'package:client_feed/src/features/feed/domain/failures/feed_rate_limited_failure.dart';
import 'package:client_feed/src/features/feed/domain/repositories/feed_repository.dart';
import 'package:client_feed/src/features/feed/domain/repositories/recent_searches_repository.dart';
import 'package:client_feed/src/features/feed/domain/usecases/clear_recent_searches_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/load_recent_searches_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/remember_search_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/remove_recent_search_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/search_events_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../support/feed_fixtures.dart';

class _MockStorage extends Mock implements LocalStorage {}

class _MockFeed extends Mock implements FeedRepository {}

class _MockFilters extends Mock implements FeedFiltersRepository {}

class _MockRecents extends Mock implements RecentSearchesRepository {}

class _MockTokens extends Mock implements SessionStatusRepository {}

class _MockChoices extends Mock implements GuestChoicesStore {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

void main() {
  setUpAll(() {
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
    registerFallbackValue(const FeedQuery());
  });

  group('RecentSearchesRepositoryImpl', () {
    late _MockStorage storage;
    late RecentSearchesRepositoryImpl repository;
    String? stored;

    setUp(() {
      storage = _MockStorage();
      stored = null;
      repository = RecentSearchesRepositoryImpl(storage);
      when(
        () => storage.read(key: RecentSearchesRepositoryImpl.storageKey),
      ).thenAnswer((_) async => stored);
      when(
        () => storage.write(
          key: RecentSearchesRepositoryImpl.storageKey,
          value: any(named: 'value'),
        ),
      ).thenAnswer((invocation) async {
        stored = invocation.namedArguments[#value] as String;
      });
      when(
        () => storage.delete(key: RecentSearchesRepositoryImpl.storageKey),
      ).thenAnswer((_) async => stored = null);
    });

    test(
      'keeps the newest first and a query once, whatever its case',
      () async {
        (await repository.add('chess')).value;
        (await repository.add('volleyball')).value;
        final after = (await repository.add('  Chess ')).value;

        expect(after, ['Chess', 'volleyball']);
        expect((await repository.read()).value, ['Chess', 'volleyball']);
      },
    );

    test('keeps at most ten queries', () async {
      for (var i = 0; i < 12; i++) {
        (await repository.add('query $i')).value;
      }

      final queries = (await repository.read()).value;

      expect(queries.length, RecentSearchesRepository.maxQueries);
      expect(queries.first, 'query 11');
      expect(queries.last, 'query 2');
    });

    test('a blank query is not kept', () async {
      expect((await repository.add('   ')).value, isEmpty);
      expect(stored, isNull);
    });

    test('removes one query and clears all', () async {
      (await repository.add('a1')).value;
      (await repository.add('b2')).value;

      expect((await repository.remove('a1')).value, ['b2']);
      expect((await repository.clear()).value, isEmpty);
      expect(stored, isNull);
    });

    test('an unreadable history reads as empty', () async {
      stored = 'not json';
      expect((await repository.read()).value, isEmpty);
      stored = jsonEncode({'a': 1});
      expect((await repository.read()).value, isEmpty);
    });

    test('a storage that fails is a failure', () async {
      when(
        () => storage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenThrow(StateError('full'));

      expect((await repository.add('chess')).isLeft(), isTrue);
    });
  });

  group('use cases', () {
    late _MockFeed feed;
    late _MockFilters filters;
    late _MockRecents recents;
    late _MockTokens tokens;
    late _MockChoices choices;
    late _MockAnalyticsProvider analytics;
    late SearchEventsUseCase search;

    setUp(() {
      feed = _MockFeed();
      filters = _MockFilters();
      recents = _MockRecents();
      tokens = _MockTokens();
      choices = _MockChoices();
      analytics = _MockAnalyticsProvider();
      when(() => analytics.track(any())).thenAnswer((_) async {});
      Analytics.initialize([analytics]);
      when(() => tokens.isSignedIn())
          .thenAnswer((_) async => const Right(false));
      when(
        () => choices.read(),
      ).thenAnswer((_) async => const Right(GuestChoices(cityId: 'city-1')));
      when(() => filters.read())
          .thenAnswer((_) async => const Right(FeedFilters.empty));
      when(() => recents.add(any())).thenAnswer((_) async => const Right([]));
      when(
        () => feed.searchEvents(
          text: any(named: 'text'),
          page: any(named: 'page'),
          cityId: any(named: 'cityId'),
          query: any(named: 'query'),
        ),
      ).thenAnswer((_) async => Right(feedPage([feedCard()])));
      search = SearchEventsUseCase(
        feed,
        ReadGuestCityUseCase(tokens, choices),
        filters,
        recents,
      );
    });

    test('a guest searches the device city with the active filters', () async {
      when(() => filters.read()).thenAnswer(
        (_) async =>
            const Right(FeedFilters(languages: ['kk'], hasFreeSeats: true)),
      );

      final result = await search(const SearchEventsParams(text: ' волейбол '));

      expect(result.isRight(), isTrue);
      verify(
        () => feed.searchEvents(
          text: 'волейбол',
          page: 1,
          cityId: 'city-1',
          query: const FeedQuery(languages: ['kk'], hasFreeSeats: true),
        ),
      ).called(1);
    });

    test('a filter city wins; a user sends no device city', () async {
      when(() => tokens.isSignedIn())
          .thenAnswer((_) async => const Right(true));

      await search(const SearchEventsParams(text: 'chess'));
      verify(
        () => feed.searchEvents(
          text: 'chess',
          page: 1,
        ),
      ).called(1);
      verifyNever(() => choices.read());

      when(
        () => filters.read(),
      ).thenAnswer((_) async => const Right(FeedFilters(cityId: 'city-2')));
      await search(const SearchEventsParams(text: 'chess'));
      verify(
        () => feed.searchEvents(
          text: 'chess',
          page: 1,
          cityId: 'city-2',
        ),
      ).called(1);
    });

    test('fewer than 2 characters is not searched', () async {
      final result = await search(const SearchEventsParams(text: ' a '));

      expect(result.getOrElse(() => throw StateError('left')).events, isEmpty);
      verifyNever(
        () => feed.searchEvents(
          text: any(named: 'text'),
          page: any(named: 'page'),
          cityId: any(named: 'cityId'),
          query: any(named: 'query'),
        ),
      );
    });

    test('a submitted query with results is remembered once', () async {
      await search(const SearchEventsParams(text: 'chess', remember: true));
      verify(() => recents.add('chess')).called(1);

      await search(const SearchEventsParams(text: 'chess'));
      await search(
        const SearchEventsParams(text: 'chess', page: 2, remember: true),
      );
      verifyNever(() => recents.add('chess'));
    });

    test('a submitted query with no results is not remembered', () async {
      when(
        () => feed.searchEvents(
          text: any(named: 'text'),
          page: any(named: 'page'),
          cityId: any(named: 'cityId'),
          query: any(named: 'query'),
        ),
      ).thenAnswer((_) async => Right(feedPage(const [])));

      await search(const SearchEventsParams(text: 'zzzz', remember: true));

      verifyNever(() => recents.add(any()));
    });

    test('a failure is returned and tracked once, without the query', () async {
      when(
        () => feed.searchEvents(
          text: any(named: 'text'),
          page: any(named: 'page'),
          cityId: any(named: 'cityId'),
          query: any(named: 'query'),
        ),
      ).thenAnswer(
        (_) async => const Left(FeedRateLimitedFailure(source: 'test')),
      );

      final result = await search(const SearchEventsParams(text: 'secret'));

      expect(
        result.fold((failure) => failure, (_) => null),
        isA<FeedRateLimitedFailure>(),
      );
      final event =
          verify(() => analytics.track(captureAny())).captured.single
              as AnalyticsEvent;
      expect(event.name, 'feed_search_usecase_failure');
      expect(event.properties.toString(), isNot(contains('secret')));
    });

    test('an unreadable session is a failure', () async {
      when(
        () => tokens.isSignedIn(),
      ).thenAnswer((_) async => const Left(UnknownFailure(source: 'test')));

      final result = await search(const SearchEventsParams(text: 'chess'));

      expect(
        result.fold((failure) => failure, (_) => null),
        isA<UnknownFailure>(),
      );
    });

    test('the history use cases never fail', () async {
      List<String> listOf(Either<Failure, List<String>> result) =>
          result.getOrElse(() => throw StateError('left'));
      when(() => recents.read()).thenAnswer((_) async => const Right(['a1']));
      when(() => recents.remove(any()))
          .thenAnswer((_) async => const Right(['b2']));
      when(() => recents.clear()).thenAnswer((_) async => const Right([]));

      expect(
        listOf(await LoadRecentSearchesUseCase(recents)(const NoParams())),
        ['a1'],
      );
      expect(listOf(await RemoveRecentSearchUseCase(recents)('a1')), ['b2']);
      expect(
        listOf(await ClearRecentSearchesUseCase(recents)(const NoParams())),
        isEmpty,
      );
      expect((await RememberSearchUseCase(recents)('chess')).isRight(), isTrue);

      when(() => recents.read())
          .thenAnswer((_) async => const Left(UnknownFailure(source: 'test')));
      when(() => recents.add(any()))
          .thenAnswer((_) async => const Left(UnknownFailure(source: 'test')));
      expect(
        listOf(await LoadRecentSearchesUseCase(recents)(const NoParams())),
        isEmpty,
      );
      expect((await RememberSearchUseCase(recents)('chess')).isRight(), isTrue);
    });
  });
}

extension _EitherValue<T> on Either<Failure, T> {
  T get value => getOrElse(() => throw StateError('$this'));
}
