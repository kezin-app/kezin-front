import 'package:client_events/src/features/event_editor/data/api/event_publish/kezin_event_publish_api.dart'
    as api;
import 'package:client_events/src/features/event_editor/data/datasources/event_publish_remote_data_source.dart';
import 'package:client_events/src/features/event_editor/data/repositories/event_publish_repository_impl.dart';
import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_content_prohibited_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_photo_invalid_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/organizing_restricted_failure.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/event_editor_fixtures.dart';

class _MockRemote extends Mock implements EventPublishRemoteDataSource {}

DioException _status(
  int status,
  String errorCode, {
  Map<String, Object?>? more,
}) {
  final request = RequestOptions(path: '/v1/events');
  return DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response<Object?>(
      requestOptions: request,
      statusCode: status,
      data: {
        'message': 'Refused',
        'code': status,
        'details': {
          'status_code': status,
          'error_code': errorCode,
          'type': 'dialog',
          ...?more,
        },
      },
    ),
  );
}

Map<String, Object?> _map(Object? value) =>
    value is Map<String, Object?> ? value : <String, Object?>{};

void main() {
  late _MockRemote remote;
  late EventPublishRepositoryImpl repository;

  setUpAll(
    () => registerFallbackValue(
      const api.EventCreateRequest(
        clientDraftId: '',
        type: '',
        title: '',
        description: '',
        categoryId: '',
        languages: [],
        startAt: '',
        endAt: '',
        cityId: '',
        location: api.EventLocationInput(placeId: null, address: null),
        capacity: 0,
        joinPolicy: '',
      ),
    ),
  );

  setUp(() {
    remote = _MockRemote();
    repository = EventPublishRepositoryImpl(remote);
  });

  api.EventPublishResponse response(String outcome) =>
      api.EventPublishResponse.fromJson({
        'event': {'event_id': 'e-9', 'state': 'under_review'},
        'outcome': outcome,
        'join_policy_adjusted': false,
        'warnings': [
          {'code': 'PLACE_CLOSED', 'message': 'The place is closed'},
        ],
      });

  Future<Map<String, Object?>> sentBody(EventDraft draft) async {
    late api.EventCreateRequest sent;
    when(() => remote.create(any())).thenAnswer((invocation) async {
      sent = invocation.positionalArguments.first as api.EventCreateRequest;
      return response('published');
    });
    await repository.create(draft, cityId: 'city-1');
    return sent.toJson();
  }

  test(
    'the outcome under_review is an event under review, with its warnings',
    () async {
      when(() => remote.create(any())).thenAnswer(
        (_) async => response('under_review'),
      );

      final result = (await repository.create(
        validDraft(),
        cityId: 'c',
      )).getOrElse(() => throw StateError('failed'));

      expect(result.eventId, 'e-9');
      expect(result.underReview, isTrue);
      expect(result.warnings, ['The place is closed']);
    },
  );

  test('a published outcome is not under review', () async {
    when(() => remote.create(any()))
        .thenAnswer((_) async => response('published'));

    expect(
      (await repository.create(
        validDraft(),
        cityId: 'c',
      )).getOrElse(() => throw StateError('failed')).underReview,
      isFalse,
    );
  });

  test('a catalog place is sent by its id only, times in UTC', () async {
    final body = await sentBody(
      validDraft().copyWith(
        clientDraftId: 'draft-1',
        joinPolicy: DraftJoinPolicy.approval,
      ),
    );

    expect(body['client_draft_id'], 'draft-1');
    expect(body['type'], 'public');
    expect(body['city_id'], 'city-1');
    expect(body['join_policy'], 'approval');
    expect(body['start_at'], '2026-12-05T08:00:00.000Z');
    expect(body['languages'], ['ru']);
    final location = _map(body['location']);
    expect(location['place_id'], 'place-1');
    expect(location['address'], isNull);
  });

  test(
    'an address is sent with its point; restriction, attributes and photos too',
    () async {
      final body = await sentBody(
        validDraft().copyWith(
          location: const DraftLocation(
            address: 'Abay 10',
            latitude: 43.2,
            longitude: 76.9,
          ),
          meetingPoint: const DraftMeetingPoint(
            address: 'Gate',
            latitude: 43.3,
            longitude: 76.8,
            note: ' by the sign ',
          ),
          restriction: const DraftRestriction(
            ageMin: 18,
            gender: DraftGender.female,
            justification: DraftJustification.comfortAndTrust,
          ),
          skillLevel: DraftSkillLevel.beginner,
          equipment: 'Water',
          photos: const [
            DraftPhoto(mediaId: 'm-1', url: 'u'),
            DraftPhoto(mediaId: 'm-2', url: 'u'),
          ],
          photosAltText: ' Summit ',
        ),
      );

      final location = _map(body['location']);
      expect(location['place_id'], isNull);
      expect(
        _map(_map(location['address'])['point'])['lat'],
        43.2,
      );
      expect(
        _map(body['meeting_point'])['note'],
        'by the sign',
      );
      expect(
        _map(body['restriction'])['justification'],
        'comfort_and_trust_in_group',
      );
      expect(
        _map(body['attributes'])['skill_level'],
        'beginner',
      );
      // The one description of the photos is the alt text of each.
      expect(body['photos'], [
        {'media_id': 'm-1', 'alt_text': 'Summit'},
        {'media_id': 'm-2', 'alt_text': 'Summit'},
      ]);
    },
  );

  test(
    'ORGANIZING_RESTRICTED carries the reason and the appeal case',
    () async {
      when(() => remote.create(any())).thenThrow(
        _status(
          403,
          'ORGANIZING_RESTRICTED',
          more: {'status_reason': 'Repeated spam', 'appeal_case_id': 'case-1'},
        ),
      );

      final failure = (await repository.create(
        validDraft(),
        cityId: 'c',
      )).swap().getOrElse(() => throw StateError('ok'));

      expect(failure, isA<OrganizingRestrictedFailure>());
      expect((failure as OrganizingRestrictedFailure).reason, 'Repeated spam');
      expect(failure.appealCaseId, 'case-1');
    },
  );

  test('EVENT_CONTENT_PROHIBITED and EVENT_PHOTO_INVALID are typed', () async {
    when(() => remote.create(any()))
        .thenThrow(_status(422, 'EVENT_CONTENT_PROHIBITED'));
    expect(
      (await repository.create(
        validDraft(),
        cityId: 'c',
      )).swap().getOrElse(() => throw StateError('ok')),
      isA<EventContentProhibitedFailure>(),
    );

    when(() => remote.create(any()))
        .thenThrow(_status(422, 'EVENT_PHOTO_INVALID'));
    expect(
      (await repository.create(
        validDraft(),
        cityId: 'c',
      )).swap().getOrElse(() => throw StateError('ok')),
      isA<EventPhotoInvalidFailure>(),
    );
  });

  test(
    'another code stays a backend failure; transport errors are failures',
    () async {
      when(() => remote.create(any()))
          .thenThrow(_status(422, 'EVENT_START_IN_PAST'));
      final failure = (await repository.create(
        validDraft(),
        cityId: 'c',
      )).swap().getOrElse(() => throw StateError('ok'));
      expect(failure.details?.errorCode, 'EVENT_START_IN_PAST');

      when(() => remote.create(any())).thenThrow(Exception('offline'));
      expect(
        (await repository.create(validDraft(), cityId: 'c')).isLeft(),
        isTrue,
      );
    },
  );
}
