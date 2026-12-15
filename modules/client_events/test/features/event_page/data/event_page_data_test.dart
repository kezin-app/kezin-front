import 'dart:io';

import 'package:client_events/src/features/event_page/data/api/kezin_event_page_api.dart';
import 'package:client_events/src/features/event_page/data/datasources/event_page_remote_data_source.dart';
import 'package:client_events/src/features/event_page/data/mappers/event_page_mapper.dart';
import 'package:client_events/src/features/event_page/data/repositories/event_page_repository_impl.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_lifecycle.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_skill_level.dart';
import 'package:client_events/src/features/event_page/domain/failures/event_not_found_failure.dart';
import 'package:client_events/src/features/event_page/domain/failures/event_page_rate_limited_failure.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/event_page_fixtures.dart';

class _MockRemote extends Mock implements EventPageRemoteDataSource {}

EventDetailResponse _decode(Map<String, Object?> json) =>
    EventDetailResponse.fromJson(json);

DioException _status(int status, String errorCode) {
  final request = RequestOptions(path: '/v1/events/e-1');
  return DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response<Object?>(
      requestOptions: request,
      statusCode: status,
      data: {
        'message': 'No event',
        'code': status,
        'details': {'status_code': status, 'error_code': errorCode},
      },
    ),
  );
}

void main() {
  group('mapper', () {
    test('maps the guest view', () {
      final event = _decode(guestEventJson()).toEntity();

      expect(event.eventId, 'e-1');
      expect(event.state, EventLifecycle.published);
      expect(event.categoryName, 'Hiking');
      expect(event.languages, ['ru', 'kk']);
      expect(event.cityName, 'Almaty');
      expect(event.districtName, 'Medeu');
      expect(event.location?.address, 'Kok-Zhailau, Almaty');
      expect(event.location?.latitude, 43.19);
      expect(event.meetingPoint?.address, 'Medeu parking');
      expect(event.meetingPoint?.note, 'at the main gate');
      expect(event.capacity, 12);
      expect(event.participants, 5);
      expect(event.seatsLeft, 7);
      expect(event.waitlistOpen, isTrue);
      expect(event.restrictionLabel, '18–35');
      expect(event.skillLevel, EventSkillLevel.beginner);
      expect(event.equipment, 'Trekking shoes');
      expect(event.photos.single.url, '/media/hike.jpg');
      expect(event.organizer?.name, 'Aida Nur');
      expect(event.organizer?.isCommercial, isTrue);
      expect(event.organizer?.attendanceRatePercent, 80);
    });

    test('accepts unknown keys and unknown values', () {
      final json = guestEventJson()
        ..['a_later_field'] = {'x': 1}
        ..['state'] = 'a_new_state'
        ..['join_policy'] = 'a_new_policy';
      json['attributes'] = <String, Object?>{'skill_level': 'expert'};

      final event = _decode(json).toEntity();

      expect(event.state, EventLifecycle.other);
      expect(event.skillLevel, isNull);
      expect(event.waitlistOpen, isFalse);
    });

    test('reads the member view fields it shares and ignores the rest', () {
      final json = guestEventJson()
        ..['audience'] = 'member'
        ..['viewer'] = {'is_saved': true, 'join_availability': 'member'};

      expect(_decode(json).toEntity().title, 'Sunday hike to Kok-Zhailau');
    });

    test('a view without place details still maps', () {
      final event = _decode({
        'event_id': 'e-2',
        'audience': 'restricted',
        'state': 'published',
        'title': 'A private evening',
      }).toEntity();

      expect(event.location, isNull);
      expect(event.meetingPoint, isNull);
      expect(event.participants, isNull);
      expect(event.seatsLeft, isNull);
      expect(event.photos, isEmpty);
      expect(event.organizer, isNull);
    });

    test('a deleted organizer shows no organizer block', () {
      final json = guestEventJson();
      json['organizer'] = <String, Object?>{
        'person': <String, Object?>{
          'user_id': 'u-9',
          'display_name': 'Gone',
          'is_deleted': true,
        },
      };

      expect(_decode(json).toEntity().organizer, isNull);
    });

    test('maps a catalog place with the hours of the event date', () {
      final json = guestEventJson();
      json['location'] = <String, Object?>{
        ...(json['location'] as Map<String, Object?>?) ?? const {},
        'place': <String, Object?>{
          'place_id': 'p-1',
          'name': 'Medeu rink',
          'kind': 'venue',
          'kind_label': 'Venue · sports',
          'cover': null,
          'hours': {
            'date': '2026-12-06',
            'is_closed': false,
            'intervals': [
              {'opens': '10:00', 'closes': '24:00'},
            ],
            'access_note': null,
            'availability': 'open',
            'checked_at': '2026-11-12',
          },
        },
      };

      final place = _decode(json).toEntity().place;

      expect(place?.name, 'Medeu rink');
      expect(place?.kindLabel, 'Venue · sports');
      expect(place?.hours?.isClosed, isFalse);
      expect(place?.hours?.intervals.single.closes, '24:00');
      expect(place?.hours?.checkedAt, DateTime(2026, 11, 12));
    });

    test('seats left never go below zero', () {
      expect(eventDetail(joinedCount: 30).seatsLeft, 0);
    });

    test('maps a cancelled event with its reason', () {
      final json = guestEventJson()
        ..['state'] = 'cancelled'
        ..['cancellation'] = {
          'cancelled_at': '2026-12-01T10:00:00Z',
          'reason_code': 'weather',
          'reason_label': 'Bad weather',
        };

      final event = _decode(json).toEntity();

      expect(event.state, EventLifecycle.cancelled);
      expect(event.cancelReasonLabel, 'Bad weather');
      expect(event.cancelReasonText, isNull);
    });

    test('maps the typed text of an "Other" reason (BRQ-04 S3)', () {
      final json = guestEventJson()
        ..['state'] = 'cancelled'
        ..['cancellation'] = {
          'cancelled_at': '2026-12-01T10:00:00Z',
          'reason_code': 'other',
          'reason_label': 'Other reason',
          'reason_text': 'The hall is closed',
        };

      expect(_decode(json).toEntity().cancelReasonText, 'The hall is closed');
    });
  });

  group('repository', () {
    late _MockRemote remote;
    late EventPageRepositoryImpl repository;

    setUp(() {
      remote = _MockRemote();
      repository = EventPageRepositoryImpl(remote);
    });

    Future<Failure?> load() async => (await repository.getEvent(
      'e-1',
    )).fold((failure) => failure, (_) => null);

    test('returns the mapped event for the requested id', () async {
      when(
        () => remote.getEvent('e-1'),
      ).thenAnswer((_) async => _decode(guestEventJson()));

      final result = await repository.getEvent('e-1');

      expect(
        result.getOrElse(() => throw StateError('left')).title,
        'Sunday hike to Kok-Zhailau',
      );
    });

    test('EVENT_NOT_FOUND (404) is an EventNotFoundFailure', () async {
      when(() => remote.getEvent('e-1'))
          .thenThrow(_status(404, 'EVENT_NOT_FOUND'));

      expect(await load(), isA<EventNotFoundFailure>());
    });

    test('RATE_LIMITED (429) is a rate limit failure', () async {
      when(() => remote.getEvent('e-1'))
          .thenThrow(_status(429, 'RATE_LIMITED'));

      expect(await load(), isA<EventPageRateLimitedFailure>());
    });

    test('another backend code stays a backend failure', () async {
      when(() => remote.getEvent('e-1')).thenThrow(_status(404, 'OTHER'));

      expect(await load(), isA<BackendFailure>());
    });

    test('maps a lost connection to NoConnectionFailure', () async {
      when(() => remote.getEvent('e-1')).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/v1/events/e-1'),
          type: DioExceptionType.connectionError,
          error: const SocketException('Network is unreachable'),
        ),
      );

      expect(await load(), isA<NoConnectionFailure>());
    });

    test(
      'turns a response that breaks the contract into a failure',
      () async {
        when(() => remote.getEvent('e-1')).thenAnswer(
          (_) async => _decode(guestEventJson()..['title'] = 5),
        );

        expect(await load(), isA<InvalidResponseFailure>());
      },
    );
  });
}
