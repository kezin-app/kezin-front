import 'package:client_events/src/features/event_editor/data/api/event_places/kezin_event_places_api.dart'
    as api;
import 'package:client_events/src/features/event_editor/data/datasources/event_place_remote_data_source.dart';
import 'package:client_events/src/features/event_editor/data/repositories/event_place_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements EventPlaceRemoteDataSource {}

Map<String, Object?> _card() => {
  'place_id': 'p-1',
  'name': 'Kok-Zhailau',
  'kind': 'nature',
  'kind_label': 'Mountain',
  'district': {'id': 'd-1', 'name': 'Medeu'},
  'address': {
    'text': 'Almaty, Kok-Zhailau',
    'point': {'lat': 43.2, 'lng': 77},
  },
  'access': {
    'season_text': 'May to October',
    'entry_text': null,
    'pass_required': true,
  },
  'hours_on_date': {
    'date': '2026-12-05',
    'is_closed': false,
    'intervals': [
      {'opens': '09:00', 'closes': '18:00'},
    ],
    'note': null,
  },
  'availability': 'closed_for_season',
  'upcoming_events_count': 2,
  'unknown_key': true,
};

void main() {
  late _MockRemote remote;
  late EventPlaceRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    repository = EventPlaceRepositoryImpl(remote);
  });

  test('maps a place card, tolerating unknown keys', () async {
    when(
      () => remote.listPlaces(
        query: any(named: 'query'),
        categoryId: any(named: 'categoryId'),
        startAt: any(named: 'startAt'),
        endAt: any(named: 'endAt'),
      ),
    ).thenAnswer(
      (_) async => api.PlaceCardPage.fromJson({
        'items': [_card()],
      }),
    );

    final place = (await repository.listPlaces()).getOrElse(() => []).single;

    expect(place.id, 'p-1');
    expect(place.isNature, isTrue);
    expect(place.district, 'Medeu');
    expect(place.latitude, 43.2);
    expect(place.longitude, 77.0);
    expect(place.hours?.intervals.single.closes, '18:00');
    expect(place.access?.passRequired, isTrue);
    expect(place.isClosedForEvent, isTrue);
    expect(place.upcomingEvents, 2);
  });

  test('sends the event time in UTC', () async {
    when(
      () => remote.getPlace(
        any(),
        startAt: any(named: 'startAt'),
        endAt: any(named: 'endAt'),
      ),
    ).thenAnswer(
      (_) async => api.PlaceDetail.fromJson({
        ..._card(),
        'description': 'Long.',
        'weekly_hours': {
          'monday': [
            {'opens': '09:00', 'closes': '18:00'},
          ],
          'tuesday': <Object?>[],
        },
        'photos': [
          {'url': 'https://x/p.jpg', 'alt_text': 'View'},
        ],
      }),
    );

    final start = DateTime.utc(2026, 12, 5, 8);
    final details = (await repository.getPlace(
      'p-1',
      startAt: start,
    )).getOrElse(() => throw StateError('failed'));

    verify(
      () => remote.getPlace('p-1', startAt: '2026-12-05T08:00:00.000Z'),
    ).called(1);
    expect(details.weeklyHours.keys, [1]);
    expect(details.photos.single.altText, 'View');
    expect(details.description, 'Long.');
  });

  test('maps an address with its point', () async {
    when(() => remote.searchAddresses('abay')).thenAnswer(
      (_) async => api.GeoAddressPage.fromJson({
        'items': [
          {
            'label': 'Abay 10',
            'kind': 'address',
            'address': {
              'text': 'Abay 10, Almaty',
              'point': {'lat': 43.25, 'lng': 76.9},
            },
          },
        ],
      }),
    );

    final result = (await repository.searchAddresses(
      'abay',
    )).getOrElse(() => []);

    expect(result.single.text, 'Abay 10, Almaty');
    expect(result.single.longitude, 76.9);
  });

  test('a response that does not match is a failure, not a throw', () async {
    when(() => remote.searchAddresses(any())).thenAnswer(
      (_) async => api.GeoAddressPage.fromJson({'items': 'oops'}),
    );

    expect((await repository.searchAddresses('abay')).isLeft(), isTrue);
  });

  test('a transport error is a failure', () async {
    when(() => remote.searchAddresses(any())).thenThrow(Exception('offline'));

    expect((await repository.searchAddresses('abay')).isLeft(), isTrue);
  });
}
