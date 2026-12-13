import 'dart:async';

import 'package:client_feed/src/common/popular_places/data/api/kezin_popular_places_api.dart';
import 'package:client_feed/src/common/popular_places/data/datasources/popular_places_remote_data_source.dart';
import 'package:client_feed/src/common/popular_places/data/mappers/popular_places_mapper.dart';
import 'package:client_feed/src/common/popular_places/data/repositories/popular_places_repository_impl.dart';
import 'package:client_feed/src/common/popular_places/domain/entities/popular_place.dart';
import 'package:client_feed/src/common/popular_places/domain/repositories/popular_places_repository.dart';
import 'package:client_feed/src/common/popular_places/domain/usecases/load_popular_places_use_case.dart';
import 'package:client_feed/src/common/popular_places/presentation/blocs/popular_places/popular_places_bloc.dart';
import 'package:client_feed/src/common/session/domain/repositories/session_status_repository.dart';
import 'package:client_feed/src/common/session/domain/usecases/read_guest_city_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockRemote extends Mock implements PopularPlacesRemoteDataSource {}

class _MockRepository extends Mock implements PopularPlacesRepository {}

class _MockTokens extends Mock implements SessionStatusRepository {}

class _MockChoices extends Mock implements GuestChoicesStore {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

class _MockLoad extends Mock implements LoadPopularPlacesUseCase {}

const _place = PopularPlace(
  id: 'p-1',
  name: 'Central Park',
  kindLabel: 'Nature · park',
  coverUrl: '/media/park.jpg',
  coverAlt: 'The park',
  upcomingEventsCount: 0,
);

void main() {
  setUpAll(() {
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
    registerFallbackValue(const NoParams());
  });

  group('data', () {
    late _MockRemote remote;
    late PopularPlacesRepositoryImpl repository;

    setUp(() {
      remote = _MockRemote();
      repository = PopularPlacesRepositoryImpl(remote);
    });

    test('maps a place card with its kind, cover and count', () async {
      when(
        () => remote.listPlaces(
          limit: any(named: 'limit'),
          cityId: any(named: 'cityId'),
        ),
      ).thenAnswer(
        (_) async => PlaceCardPageResponse.fromJson(const {
          'items': [
            {
              'place_id': 'p-1',
              'name': 'Central Park',
              'kind_label': 'Nature · park',
              'cover': {
                'media_id': 'm-1',
                'url': '/media/park.jpg',
                'alt_text': 'The park',
              },
              'address': {
                'text': 'Gogol St 1',
                'point': {'lat': 1, 'lng': 2},
              },
              'short_description': 'The old park',
              'upcoming_events_count': 0,
              'hours_on_date': null,
            },
            {'place_id': 'p-2', 'name': 'Chess Cafe'},
          ],
          'pagination': {'page': 1},
        }),
      );

      final result = await repository.list(cityId: 'city-1');

      final places = result.getOrElse(() => throw StateError('left'));
      expect(places, hasLength(2));
      expect(places.first, _place);
      expect(places.last.coverUrl, isNull);
      verify(
        () => remote.listPlaces(
          limit: PopularPlacesRepository.limit,
          cityId: 'city-1',
        ),
      ).called(1);
    });

    test('a response off the contract is a failure', () async {
      when(
        () => remote.listPlaces(
          limit: any(named: 'limit'),
          cityId: any(named: 'cityId'),
        ),
      ).thenThrow(StateError('bad'));

      final result = await repository.list();

      expect(
        result.fold((failure) => failure, (_) => null),
        isA<InvalidResponseFailure>(),
      );
    });

    test('the mapper keeps the server order', () {
      final page = PlaceCardPageResponse.fromJson(const {
        'items': [
          {'place_id': 'b', 'name': 'B'},
          {'place_id': 'a', 'name': 'A'},
        ],
      });

      expect(page.toEntities().map((p) => p.id), ['b', 'a']);
    });
  });

  group('use case and bloc', () {
    late _MockRepository repository;
    late _MockTokens tokens;
    late _MockChoices choices;
    late _MockAnalyticsProvider analytics;

    setUp(() {
      repository = _MockRepository();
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
      when(
        () => repository.list(cityId: any(named: 'cityId')),
      ).thenAnswer((_) async => const Right([_place]));
    });

    test('a guest asks for the device city, a user for none', () async {
      final useCase = LoadPopularPlacesUseCase(
        repository,
        ReadGuestCityUseCase(tokens, choices),
      );

      await useCase(const NoParams());
      verify(() => repository.list(cityId: 'city-1')).called(1);

      when(() => tokens.isSignedIn())
          .thenAnswer((_) async => const Right(true));
      await useCase(const NoParams());
      verify(() => repository.list()).called(1);
    });

    test('a failure is tracked once, without the city', () async {
      when(
        () => repository.list(cityId: any(named: 'cityId')),
      ).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );

      final result = await LoadPopularPlacesUseCase(
        repository,
        ReadGuestCityUseCase(tokens, choices),
      )(const NoParams());

      expect(result.isLeft(), isTrue);
      final event =
          verify(() => analytics.track(captureAny())).captured.single
              as AnalyticsEvent;
      expect(event.name, 'popular_places_usecase_failure');
      expect(event.properties.toString(), isNot(contains('city-1')));
    });

    test('a throwing collaborator becomes an UnknownFailure', () async {
      when(() => tokens.isSignedIn())
          .thenAnswer((_) async => const Left(UnknownFailure(source: 'test')));

      final result = await LoadPopularPlacesUseCase(
        repository,
        ReadGuestCityUseCase(tokens, choices),
      )(const NoParams());

      expect(
        result.fold((failure) => failure, (_) => null),
        isA<UnknownFailure>(),
      );
    });

    test('the bloc loads the places; a failed reload keeps them', () async {
      final load = _MockLoad();
      when(
        () => load(any()),
      ).thenAnswer((_) async => const Right([_place]));
      final bloc = PopularPlacesBloc(load);
      addTearDown(bloc.close);

      bloc.add(const PopularPlacesEvent.started());
      await bloc.stream.firstWhere((s) => s.status.isSuccess);
      expect(bloc.state.places, [_place]);

      when(() => load(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );
      bloc.add(const PopularPlacesEvent.started());
      await bloc.stream.firstWhere((s) => s.status.isError);
      expect(bloc.state.places, [_place]);
    });

    test('a newer request replaces one that runs (BRQ-14 AC2)', () async {
      const russian = PopularPlace(id: 'p-1', name: 'Центральный парк');
      final old = Completer<Either<Failure, List<PopularPlace>>>();
      final load = _MockLoad();
      when(() => load(any())).thenAnswer((_) => old.future);
      final bloc = PopularPlacesBloc(load);
      addTearDown(bloc.close);
      bloc.add(const PopularPlacesEvent.started());
      await pumpEventQueue();

      when(() => load(any())).thenAnswer((_) async => const Right([russian]));
      bloc.add(const PopularPlacesEvent.started());
      await pumpEventQueue();
      old.complete(const Right([_place]));
      await pumpEventQueue();

      expect(bloc.state.places, [russian]);
    });
  });
}
