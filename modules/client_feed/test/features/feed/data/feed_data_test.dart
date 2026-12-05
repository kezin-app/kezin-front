import 'dart:convert';
import 'dart:io';

import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/features/feed/data/api/kezin_feed_api.dart';
import 'package:client_feed/src/features/feed/data/datasources/feed_remote_data_source.dart';
import 'package:client_feed/src/features/feed/data/mappers/feed_mapper.dart';
import 'package:client_feed/src/features/feed/data/repositories/feed_repository_impl.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_time_group.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_viewer_status.dart';
import 'package:client_feed/src/features/feed/domain/failures/feed_rate_limited_failure.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/feed_fixtures.dart';

class _MockRemote extends Mock implements FeedRemoteDataSource {}

class _MockStorage extends Mock implements LocalStorage {}

EventFeedResponse _decode(Map<String, Object?> json) =>
    EventFeedResponse.fromJson(json);

DioException _status(int status, String errorCode) {
  final request = RequestOptions(path: '/v1/feed');
  return DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response<Object?>(
      requestOptions: request,
      statusCode: status,
      data: {
        'message': 'Slow down',
        'code': status,
        'details': {'status_code': status, 'error_code': errorCode},
      },
    ),
  );
}

void main() {
  group('mapper', () {
    test('maps a guest card', () {
      final page = _decode(pageJson([cardJson()], hasNext: true)).toEntity();

      expect(page.hasNext, isTrue);
      expect(page.page, 1);
      expect(page.fromCache, isFalse);
      expect(page.events.single, feedCard());
    });

    test('maps the viewer state of a signed-in user', () {
      final going = _decode(
        pageJson([
          cardJson(viewer: {'participation_status': 'going', 'is_saved': true}),
        ]),
      ).toEntity();
      final waitlisted = _decode(
        pageJson([
          cardJson(
            viewer: {'participation_status': null, 'waitlist_position': 3},
          ),
        ]),
      ).toEntity();

      expect(going.events.single.viewerStatus, FeedViewerStatus.going);
      expect(
        waitlisted.events.single.viewerStatus,
        FeedViewerStatus.waitlisted,
      );
      expect(waitlisted.events.single.waitlistPosition, 3);
    });

    test('accepts unknown keys and unknown values', () {
      final json =
          cardJson(
              group: 'next_year',
              viewer: {
                'participation_status': 'a_new_status',
              },
            )
            ..['a_later_field'] = 1
            ..['state'] = 'a_new_state';

      final card = _decode(pageJson([json])).toEntity().events.single;

      expect(card.group, FeedTimeGroup.later);
      expect(card.viewerStatus, FeedViewerStatus.none);
      expect(card.isCancelled, isFalse);
    });

    test('a cancelled card is marked', () {
      final card = _decode(
        pageJson([cardJson()..['state'] = 'cancelled']),
      ).toEntity().events.single;

      expect(card.isCancelled, isTrue);
    });

    test('a deleted organizer shows no organizer block', () {
      final json = cardJson()
        ..['organizer'] = <String, Object?>{
          'person': <String, Object?>{
            'user_id': 'u-9',
            'display_name': 'Gone',
            'is_deleted': true,
          },
        };

      expect(
        _decode(pageJson([json])).toEntity().events.single.organizer,
        isNull,
      );
    });

    test('seats left count the organizer and never go below zero', () {
      expect(feedCard().participants, 5);
      expect(feedCard().seatsLeft, 7);
      expect(feedCard(joined: 30).seatsLeft, 0);
    });
  });

  group('repository', () {
    late _MockRemote remote;
    late _MockStorage storage;
    late FeedRepositoryImpl repository;
    final stored = <String, String>{};

    setUp(() {
      stored.clear();
      remote = _MockRemote();
      storage = _MockStorage();
      when(
        () => storage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenAnswer((invocation) async {
        stored[invocation.namedArguments[#key] as String] =
            invocation.namedArguments[#value] as String;
      });
      when(() => storage.read(key: any(named: 'key'))).thenAnswer(
        (invocation) async => stored[invocation.namedArguments[#key]],
      );
      repository = FeedRepositoryImpl(remote, storage);
    });

    void answer(Map<String, Object?> json) => when(
      () => remote.listFeed(
        page: any(named: 'page'),
        limit: any(named: 'limit'),
        cityId: any(named: 'cityId'),
        mode: any(named: 'mode'),
        rankingInterestIds: any(named: 'rankingInterestIds'),
        categoryIds: any(named: 'categoryIds'),
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
        languages: any(named: 'languages'),
        hasFreeSeats: any(named: 'hasFreeSeats'),
      ),
    ).thenAnswer((_) async => _decode(json));

    void fail(Object error) => when(
      () => remote.listFeed(
        page: any(named: 'page'),
        limit: any(named: 'limit'),
        cityId: any(named: 'cityId'),
        mode: any(named: 'mode'),
        rankingInterestIds: any(named: 'rankingInterestIds'),
        categoryIds: any(named: 'categoryIds'),
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
        languages: any(named: 'languages'),
        hasFreeSeats: any(named: 'hasFreeSeats'),
      ),
    ).thenThrow(error);

    Future<Failure?> failureOf({int page = 1}) async =>
        (await repository.loadFeed(page: page)).fold((f) => f, (_) => null);

    test('asks for 20 per page with the guest choices', () async {
      answer(pageJson([cardJson()]));

      await repository.loadFeed(
        page: 2,
        cityId: 'city-1',
        rankingInterestIds: const ['i-1', 'i-2'],
      );

      verify(
        () => remote.listFeed(
          page: 2,
          limit: 20,
          cityId: 'city-1',
          rankingInterestIds: const ['i-1', 'i-2'],
        ),
      ).called(1);
    });

    test('sends no ranking interests when there are none', () async {
      answer(pageJson([cardJson()]));

      await repository.loadFeed(page: 1);

      verify(
        () => remote.listFeed(page: 1, limit: 20),
      ).called(1);
    });

    test('caches the first page per city and reads it back', () async {
      answer(pageJson([cardJson()], hasNext: true));

      await repository.loadFeed(page: 1, cityId: 'city-1');
      final cached = (await repository.readCachedFeed(cityId: 'city-1')).value;

      expect(stored.keys, ['feed_first_page_city-1_server']);
      expect(cached?.events.single, feedCard());
      expect(cached?.hasNext, isTrue);
      expect((await repository.readCachedFeed(cityId: 'other')).value, isNull);
    });

    test('caches a guest page per feed mode and sends the mode', () async {
      answer(pageJson([cardJson()]));

      await repository.loadFeed(
        page: 1,
        mode: FeedMode.nonPersonalized,
      );

      expect(stored.keys, ['feed_first_page_default_non_personalized']);
      verify(
        () => remote.listFeed(
          page: 1,
          limit: 20,
          mode: 'non_personalized',
        ),
      ).called(1);
      expect(
        (await repository.readCachedFeed(mode: FeedMode.nonPersonalized)).value,
        isNotNull,
      );
      expect(
        (await repository.readCachedFeed(mode: FeedMode.personalized)).value,
        isNull,
      );
    });

    test('sends the filters and caches no filtered page', () async {
      answer(pageJson([cardJson()]));

      await repository.loadFeed(
        page: 1,
        query: const FeedQuery(
          categoryIds: ['c-1'],
          dateFrom: '2026-12-05',
          dateTo: '2026-12-06',
          languages: ['kk'],
          hasFreeSeats: true,
        ),
      );

      expect(stored, isEmpty);
      verify(
        () => remote.listFeed(
          page: 1,
          limit: 20,
          categoryIds: ['c-1'],
          dateFrom: '2026-12-05',
          dateTo: '2026-12-06',
          languages: ['kk'],
          hasFreeSeats: true,
        ),
      ).called(1);
    });

    group('search', () {
      void answerSearch(Map<String, Object?> json) => when(
        () => remote.searchEvents(
          text: any(named: 'text'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          cityId: any(named: 'cityId'),
          categoryIds: any(named: 'categoryIds'),
          dateFrom: any(named: 'dateFrom'),
          dateTo: any(named: 'dateTo'),
          languages: any(named: 'languages'),
          hasFreeSeats: any(named: 'hasFreeSeats'),
        ),
      ).thenAnswer((_) async => _decode(json));

      test(
        'sends the text, the city and the filters, caches nothing',
        () async {
          answerSearch(pageJson([cardJson()], hasNext: true));

          final result = await repository.searchEvents(
            text: 'volley',
            page: 2,
            cityId: 'city-1',
            query: const FeedQuery(hasFreeSeats: true, languages: ['ru']),
          );

          expect(
            result.getOrElse(() => throw StateError('left')).hasNext,
            isTrue,
          );
          verify(
            () => remote.searchEvents(
              text: 'volley',
              page: 2,
              limit: 20,
              cityId: 'city-1',
              languages: ['ru'],
              hasFreeSeats: true,
            ),
          ).called(1);
          expect(stored, isEmpty);
        },
      );

      test('RATE_LIMITED (429) is a rate limit failure', () async {
        when(
          () => remote.searchEvents(
            text: any(named: 'text'),
            page: any(named: 'page'),
            limit: any(named: 'limit'),
            cityId: any(named: 'cityId'),
            categoryIds: any(named: 'categoryIds'),
            dateFrom: any(named: 'dateFrom'),
            dateTo: any(named: 'dateTo'),
            languages: any(named: 'languages'),
            hasFreeSeats: any(named: 'hasFreeSeats'),
          ),
        ).thenThrow(_status(429, 'RATE_LIMITED'));

        final result = await repository.searchEvents(text: 'ab', page: 1);

        expect(
          result.fold((failure) => failure, (_) => null),
          isA<FeedRateLimitedFailure>(),
        );
      });

      test('a response off the contract is a failure', () async {
        when(
          () => remote.searchEvents(
            text: any(named: 'text'),
            page: any(named: 'page'),
            limit: any(named: 'limit'),
            cityId: any(named: 'cityId'),
            categoryIds: any(named: 'categoryIds'),
            dateFrom: any(named: 'dateFrom'),
            dateTo: any(named: 'dateTo'),
            languages: any(named: 'languages'),
            hasFreeSeats: any(named: 'hasFreeSeats'),
          ),
        ).thenThrow(StateError('bad'));

        final result = await repository.searchEvents(text: 'ab', page: 1);

        expect(
          result.fold((failure) => failure, (_) => null),
          isA<InvalidResponseFailure>(),
        );
      });
    });

    test('does not cache later pages', () async {
      answer(pageJson([cardJson()], page: 2));

      await repository.loadFeed(page: 2);

      expect(stored, isEmpty);
    });

    test('an unreadable cache reads as empty', () async {
      stored['feed_first_page_default_server'] = 'not json';

      expect((await repository.readCachedFeed()).value, isNull);

      stored['feed_first_page_default_server'] = jsonEncode({'items': 1});
      expect((await repository.readCachedFeed()).value, isNull);
    });

    test('RATE_LIMITED (429) is a rate limit failure', () async {
      fail(_status(429, 'RATE_LIMITED'));

      expect(await failureOf(), isA<FeedRateLimitedFailure>());
    });

    test('another backend code stays a backend failure', () async {
      fail(_status(422, 'CITY_INVALID'));

      expect(await failureOf(), isA<BackendFailure>());
    });

    test('maps a lost connection to NoConnectionFailure', () async {
      fail(
        DioException(
          requestOptions: RequestOptions(path: '/v1/feed'),
          type: DioExceptionType.connectionError,
          error: const SocketException('Network is unreachable'),
        ),
      );

      expect(await failureOf(), isA<NoConnectionFailure>());
    });

    test('turns a response that breaks the contract into a failure', () async {
      when(
        () => remote.listFeed(
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          cityId: any(named: 'cityId'),
          rankingInterestIds: any(named: 'rankingInterestIds'),
        ),
      ).thenAnswer((_) async => _decode({'items': 5}));

      expect(await failureOf(), isNotNull);
    });
  });
}

extension _EitherValue<T> on Either<Failure, T> {
  T get value => getOrElse(() => throw StateError('$this'));
}
