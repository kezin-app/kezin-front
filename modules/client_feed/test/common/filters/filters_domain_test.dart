import 'dart:convert';

import 'package:client_feed/src/common/filters/data/datasources/feed_count_remote_data_source.dart';
import 'package:client_feed/src/common/filters/data/repositories/feed_count_repository_impl.dart';
import 'package:client_feed/src/common/filters/data/repositories/feed_filters_repository_impl.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filter_options.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/domain/repositories/feed_count_repository.dart';
import 'package:client_feed/src/common/filters/domain/repositories/feed_filters_repository.dart';
import 'package:client_feed/src/common/filters/domain/usecases/count_feed_matches_use_case.dart';
import 'package:client_feed/src/common/filters/domain/usecases/load_feed_filter_options_use_case.dart';
import 'package:client_feed/src/common/filters/domain/usecases/load_feed_filters_use_case.dart';
import 'package:client_feed/src/common/filters/domain/usecases/save_feed_filters_use_case.dart';
import 'package:client_feed/src/common/session/domain/repositories/session_status_repository.dart';
import 'package:client_feed/src/common/session/domain/usecases/read_guest_city_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockStorage extends Mock implements LocalStorage {}

class _MockRepository extends Mock implements FeedFiltersRepository {}

class _MockCountRepository extends Mock implements FeedCountRepository {}

class _MockRemote extends Mock implements FeedCountRemoteDataSource {}

class _MockCatalogs extends Mock implements CatalogRepository {}

class _MockTokens extends Mock implements SessionStatusRepository {}

class _MockChoices extends Mock implements GuestChoicesStore {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

const _almaty = CatalogCity(
  id: 'city-almaty',
  slug: 'almaty',
  name: 'Almaty',
  isDefault: true,
);
const _astana = CatalogCity(
  id: 'city-astana',
  slug: 'astana',
  name: 'Astana',
  isDefault: false,
);
const _running = CatalogCategory(
  id: 'cat-run',
  slug: 'running',
  name: 'Running',
  position: 2,
);
const _chess = CatalogCategory(
  id: 'cat-chess',
  slug: 'chess',
  name: 'Chess',
  position: 1,
);

void main() {
  setUpAll(() {
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
    registerFallbackValue(FeedFilters.empty);
    registerFallbackValue(const FeedQuery());
  });

  group('FeedFilters', () {
    test('counts one per city, date, free seats, interest and language', () {
      expect(FeedFilters.empty.activeCount, 0);
      expect(FeedFilters.empty.isEmpty, isTrue);
      const filters = FeedFilters(
        cityId: 'c',
        categoryIds: ['a', 'b'],
        date: FeedDatePreset.today,
        languages: ['ru'],
        hasFreeSeats: true,
      );
      expect(filters.activeCount, 6);
      expect(filters.isEmpty, isFalse);
    });

    test('the base city is no filter', () {
      final chosen = FeedFilters.empty.withCity('b', baseCityId: 'a');
      expect(chosen.cityId, 'b');
      expect(chosen.withCity('a', baseCityId: 'a').cityId, isNull);
    });

    test('interests and languages toggle and languages keep their order', () {
      final filters = FeedFilters.empty
          .withCategory('a', selected: true)
          .withCategory('b', selected: true)
          .withCategory('a', selected: false)
          .withLanguage('en', selected: true)
          .withLanguage('kk', selected: true);
      expect(filters.categoryIds, ['b']);
      expect(filters.languages, ['kk', 'en']);
    });

    test('a preset replaces the own dates and the own dates replace it', () {
      final span = FeedDateSpan(
        from: DateTime.utc(2026, 12, 5),
        to: DateTime.utc(2026, 12, 8),
      );
      final custom = FeedFilters.empty.withCustomSpan(span);
      expect(custom.date, FeedDatePreset.custom);
      final preset = custom.withDate(FeedDatePreset.tomorrow);
      expect(preset.date, FeedDatePreset.tomorrow);
      expect(preset.customSpan, isNull);
    });

    test('dates are resolved in Almaty time', () {
      // Monday 2026-11-30.
      final monday = DateTime.utc(2026, 11, 30, 10);
      FeedQuery query(FeedDatePreset preset, DateTime now) =>
          FeedFilters(date: preset).toQuery(now);

      expect(query(FeedDatePreset.today, monday).dateFrom, '2026-11-30');
      expect(query(FeedDatePreset.today, monday).dateTo, '2026-11-30');
      expect(query(FeedDatePreset.tomorrow, monday).dateFrom, '2026-12-01');
      expect(query(FeedDatePreset.weekend, monday).dateFrom, '2026-12-05');
      expect(query(FeedDatePreset.weekend, monday).dateTo, '2026-12-06');
      // Saturday: the whole weekend is left; Sunday: only the Sunday.
      final saturday = DateTime.utc(2026, 12, 5, 9);
      expect(query(FeedDatePreset.weekend, saturday).dateFrom, '2026-12-05');
      final sunday = DateTime.utc(2026, 12, 6, 9);
      expect(query(FeedDatePreset.weekend, sunday).dateFrom, '2026-12-06');
      expect(query(FeedDatePreset.weekend, sunday).dateTo, '2026-12-06');
    });

    test('own dates and no date resolve as chosen', () {
      final span = FeedDateSpan(
        from: DateTime.utc(2026, 12, 5),
        to: DateTime.utc(2026, 12, 8),
      );
      final query = FeedFilters.empty
          .withCustomSpan(span)
          .withFreeSeats(value: true)
          .toQuery(DateTime.utc(2026, 11, 30));
      expect(query.dateFrom, '2026-12-05');
      expect(query.dateTo, '2026-12-08');
      expect(query.hasFreeSeats, isTrue);
      expect(FeedFilters.empty.toQuery(DateTime.utc(2026)), const FeedQuery());
    });

    test('almatyNow is five hours ahead of UTC', () {
      final difference = almatyNow().difference(DateTime.now().toUtc());
      expect(difference.inMinutes, closeTo(300, 1));
    });
  });

  group('FeedFilterOptions.offered', () {
    const options = FeedFilterOptions(
      cities: [_almaty, _astana],
      categories: [_running, _chess],
      baseCityId: 'city-almaty',
    );

    test('keeps filters the catalogs still offer', () {
      const filters = FeedFilters(
        cityId: 'city-astana',
        categoryIds: ['cat-run'],
        hasFreeSeats: true,
      );
      expect(options.offered(filters), same(filters));
    });

    test('drops a city and interests the catalogs no longer offer', () {
      const filters = FeedFilters(
        cityId: 'city-gone',
        categoryIds: ['cat-gone', 'cat-chess'],
        hasFreeSeats: true,
      );
      expect(
        options.offered(filters),
        const FeedFilters(categoryIds: ['cat-chess'], hasFreeSeats: true),
      );
    });
  });

  group('FeedFiltersRepositoryImpl', () {
    late _MockStorage storage;
    late FeedFiltersRepositoryImpl repository;
    String? stored;

    setUp(() {
      storage = _MockStorage();
      stored = null;
      repository = FeedFiltersRepositoryImpl(storage);
      when(() => storage.read(key: FeedFiltersRepositoryImpl.storageKey))
          .thenAnswer((_) async => stored);
      when(
        () => storage.write(
          key: FeedFiltersRepositoryImpl.storageKey,
          value: any(named: 'value'),
        ),
      ).thenAnswer((invocation) async {
        stored = invocation.namedArguments[#value] as String;
      });
      when(
        () => storage.delete(key: FeedFiltersRepositoryImpl.storageKey),
      ).thenAnswer((_) async => stored = null);
    });

    test('filters survive a restart on the device', () async {
      final filters = FeedFilters(
        cityId: 'c',
        categoryIds: const ['a'],
        date: FeedDatePreset.custom,
        customSpan: FeedDateSpan(
          from: DateTime.utc(2026, 12, 5),
          to: DateTime.utc(2026, 12, 8),
        ),
        languages: const ['kk', 'en'],
        hasFreeSeats: true,
      );

      (await repository.write(filters)).value;

      expect((await repository.read()).value, filters);
      expect(jsonDecode(stored ?? ''), containsPair('date', 'custom'));
    });

    test(
      'a preset is stored as a preset, so it follows the calendar',
      () async {
        (await repository.write(
          const FeedFilters(date: FeedDatePreset.weekend),
        )).value;

        expect(
          jsonDecode(stored ?? ''),
          allOf(containsPair('date', 'weekend'), containsPair('from', null)),
        );
        expect((await repository.read()).value.date, FeedDatePreset.weekend);
      },
    );

    test('empty filters delete the value', () async {
      (await repository.write(const FeedFilters(hasFreeSeats: true))).value;
      (await repository.write(FeedFilters.empty)).value;

      expect(stored, isNull);
      expect((await repository.read()).value, FeedFilters.empty);
    });

    test('an unreadable value reads as no filters', () async {
      stored = 'not json';
      expect((await repository.read()).value, FeedFilters.empty);
      stored = jsonEncode([1]);
      expect((await repository.read()).value, FeedFilters.empty);
    });

    test(
      'own dates without a range and unknown languages are dropped',
      () async {
        stored = jsonEncode({
          'date': 'custom',
          'languages': ['ru', 'xx', 3],
          'categories': ['a', 1],
        });

        final filters = (await repository.read()).value;

        expect(filters.date, isNull);
        expect(filters.languages, ['ru']);
        expect(filters.categoryIds, ['a']);
      },
    );
  });

  group('FeedCountRepositoryImpl', () {
    late _MockRemote remote;
    late FeedCountRepositoryImpl repository;

    setUp(() {
      remote = _MockRemote();
      repository = FeedCountRepositoryImpl(remote);
    });

    test('sends the filters and returns the count', () async {
      when(
        () => remote.count(
          cityId: any(named: 'cityId'),
          categoryIds: any(named: 'categoryIds'),
          dateFrom: any(named: 'dateFrom'),
          dateTo: any(named: 'dateTo'),
          languages: any(named: 'languages'),
          hasFreeSeats: any(named: 'hasFreeSeats'),
        ),
      ).thenAnswer((_) async => 7);

      final result = await repository.count(
        cityId: 'c',
        query: const FeedQuery(
          categoryIds: ['a'],
          dateFrom: '2026-12-05',
          dateTo: '2026-12-06',
          languages: ['ru'],
          hasFreeSeats: true,
        ),
      );

      expect(result, const Right<Failure, int>(7));
      verify(
        () => remote.count(
          cityId: 'c',
          categoryIds: ['a'],
          dateFrom: '2026-12-05',
          dateTo: '2026-12-06',
          languages: ['ru'],
          hasFreeSeats: true,
        ),
      ).called(1);
    });

    test('empty filters send nothing', () async {
      when(
        () => remote.count(
          cityId: any(named: 'cityId'),
          categoryIds: any(named: 'categoryIds'),
          dateFrom: any(named: 'dateFrom'),
          dateTo: any(named: 'dateTo'),
          languages: any(named: 'languages'),
          hasFreeSeats: any(named: 'hasFreeSeats'),
        ),
      ).thenAnswer((_) async => 0);

      await repository.count(query: const FeedQuery());

      verify(() => remote.count()).called(1);
    });

    test('a response off the contract is a failure', () async {
      when(
        () => remote.count(
          cityId: any(named: 'cityId'),
          categoryIds: any(named: 'categoryIds'),
          dateFrom: any(named: 'dateFrom'),
          dateTo: any(named: 'dateTo'),
          languages: any(named: 'languages'),
          hasFreeSeats: any(named: 'hasFreeSeats'),
        ),
      ).thenThrow(StateError('bad'));

      final result = await repository.count(query: const FeedQuery());

      expect(
        result.fold((failure) => failure, (_) => null),
        isA<InvalidResponseFailure>(),
      );
    });
  });

  group('use cases', () {
    late _MockRepository repository;
    late _MockCountRepository counts;
    late _MockCatalogs catalogs;
    late _MockTokens tokens;
    late _MockChoices choices;
    late _MockAnalyticsProvider analytics;

    setUp(() {
      repository = _MockRepository();
      counts = _MockCountRepository();
      catalogs = _MockCatalogs();
      tokens = _MockTokens();
      choices = _MockChoices();
      analytics = _MockAnalyticsProvider();
      when(() => analytics.track(any())).thenAnswer((_) async {});
      Analytics.initialize([analytics]);
      when(() => tokens.isSignedIn())
          .thenAnswer((_) async => const Right(false));
      when(
        () => choices.read(),
      ).thenAnswer(
        (_) async => const Right(GuestChoices(cityId: 'city-astana')),
      );
    });

    test('load returns the stored filters, none when unreadable', () async {
      final useCase = LoadFeedFiltersUseCase(repository);
      when(
        () => repository.read(),
      ).thenAnswer((_) async => const Right(FeedFilters(hasFreeSeats: true)));
      expect(
        await useCase(const NoParams()),
        const Right<Failure, FeedFilters>(FeedFilters(hasFreeSeats: true)),
      );

      when(() => repository.read())
          .thenAnswer((_) async => const Left(UnknownFailure(source: 'test')));
      expect(
        await useCase(const NoParams()),
        const Right<Failure, FeedFilters>(FeedFilters.empty),
      );
    });

    test('save stores the filters and returns them', () async {
      when(() => repository.write(any()))
          .thenAnswer((_) async => const Right(unit));

      final result = await SaveFeedFiltersUseCase(repository)(
        const FeedFilters(hasFreeSeats: true),
      );

      expect(result.isRight(), isTrue);
      verify(
        () => repository.write(const FeedFilters(hasFreeSeats: true)),
      ).called(1);
    });

    test('save reports a device that cannot store, tracked once', () async {
      when(() => repository.write(any()))
          .thenAnswer((_) async => const Left(UnknownFailure(source: 'test')));

      final result = await SaveFeedFiltersUseCase(repository)(
        const FeedFilters(hasFreeSeats: true),
      );

      expect(
        result.fold((failure) => failure, (_) => null),
        isA<UnknownFailure>(),
      );
      final event =
          verify(() => analytics.track(captureAny())).captured.single
              as AnalyticsEvent;
      expect(event.name, 'feed_filters_usecase_failure');
    });

    test('count asks with the draft city, else the guest city', () async {
      when(
        () => counts.count(
          cityId: any(named: 'cityId'),
          query: any(named: 'query'),
        ),
      ).thenAnswer((_) async => const Right(4));
      final useCase = CountFeedMatchesUseCase(
        counts,
        ReadGuestCityUseCase(tokens, choices),
      );

      await useCase(const FeedFilters(hasFreeSeats: true));
      verify(
        () => counts.count(
          cityId: 'city-astana',
          query: const FeedQuery(hasFreeSeats: true),
        ),
      ).called(1);

      await useCase(const FeedFilters(cityId: 'city-almaty'));
      verify(
        () => counts.count(cityId: 'city-almaty', query: const FeedQuery()),
      ).called(1);
    });

    test('count of a signed-in user never reads the device city', () async {
      when(() => tokens.isSignedIn())
          .thenAnswer((_) async => const Right(true));
      when(
        () => counts.count(
          cityId: any(named: 'cityId'),
          query: any(named: 'query'),
        ),
      ).thenAnswer((_) async => const Right(4));

      await CountFeedMatchesUseCase(
        counts,
        ReadGuestCityUseCase(tokens, choices),
      )(
        FeedFilters.empty,
      );

      verifyNever(() => choices.read());
      verify(() => counts.count(query: const FeedQuery())).called(1);
    });

    test('count failures are tracked without a filter value', () async {
      when(
        () => counts.count(
          cityId: any(named: 'cityId'),
          query: any(named: 'query'),
        ),
      ).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );

      final result =
          await CountFeedMatchesUseCase(
            counts,
            ReadGuestCityUseCase(tokens, choices),
          )(
            const FeedFilters(cityId: 'secret-city'),
          );

      expect(result.isLeft(), isTrue);
      final event =
          verify(() => analytics.track(captureAny())).captured.single
              as AnalyticsEvent;
      expect(event.properties.toString(), isNot(contains('secret-city')));
    });

    test('options come sorted, with the guest city as the base', () async {
      when(
        () => catalogs.cities(languageCode: 'en'),
      ).thenAnswer((_) async => const Right([_almaty, _astana]));
      when(
        () => catalogs.categories(languageCode: 'en'),
      ).thenAnswer((_) async => const Right([_running, _chess]));
      final useCase = LoadFeedFilterOptionsUseCase(
        catalogs,
        ReadGuestCityUseCase(tokens, choices),
      );

      final options = (await useCase('en')).getOrElse(
        () => throw StateError('left'),
      );

      expect(options.categories, [_chess, _running]);
      expect(options.baseCityId, 'city-astana');
      expect(options.cities, [_almaty, _astana]);
    });

    test('options of a user use the default city as the base', () async {
      when(() => tokens.isSignedIn())
          .thenAnswer((_) async => const Right(true));
      when(
        () => catalogs.cities(languageCode: 'en'),
      ).thenAnswer((_) async => const Right([_astana, _almaty]));
      when(
        () => catalogs.categories(languageCode: 'en'),
      ).thenAnswer((_) async => const Right([]));

      final result = await LoadFeedFilterOptionsUseCase(
        catalogs,
        ReadGuestCityUseCase(tokens, choices),
      )('en');

      expect(
        result.getOrElse(() => throw StateError('left')).baseCityId,
        'city-almaty',
      );
    });

    test('options without cities or with a failure are failures', () async {
      when(
        () => catalogs.cities(languageCode: 'en'),
      ).thenAnswer((_) async => const Right([]));
      when(
        () => catalogs.categories(languageCode: 'en'),
      ).thenAnswer((_) async => const Right([]));
      final useCase = LoadFeedFilterOptionsUseCase(
        catalogs,
        ReadGuestCityUseCase(tokens, choices),
      );

      expect(
        (await useCase('en')).fold((failure) => failure, (_) => null),
        isA<InvalidResponseFailure>(),
      );

      when(() => catalogs.cities(languageCode: 'en')).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );
      expect(
        (await useCase('en')).fold((failure) => failure, (_) => null),
        isA<NoConnectionFailure>(),
      );
    });

    test('FeedFilterOptions compares by value', () {
      expect(
        const FeedFilterOptions(
          cities: [_almaty],
          categories: [],
          baseCityId: 'a',
        ),
        const FeedFilterOptions(
          cities: [_almaty],
          categories: [],
          baseCityId: 'a',
        ),
      );
    });
  });
}

extension _EitherValue<T> on Either<Failure, T> {
  T get value => getOrElse(() => throw StateError('$this'));
}
