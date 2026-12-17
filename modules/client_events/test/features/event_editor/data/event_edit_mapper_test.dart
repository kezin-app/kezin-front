import 'package:client_events/src/features/event_editor/data/api/event_edit/kezin_event_edit_api.dart'
    as api;
import 'package:client_events/src/features/event_editor/data/mappers/event_edit_mapper.dart';
import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/event_editor_fixtures.dart';

Map<String, Object?> _map(Object? value) =>
    value is Map<String, Object?> ? value : <String, Object?>{};

Map<String, Object?> _address(String text, double lat, double lng) => {
  'text': text,
  'point': {'lat': lat, 'lng': lng},
};

Map<String, Object?> _view({Map<String, Object?> more = const {}}) => {
  'event_id': 'e-1',
  'state': 'published',
  'type': 'private',
  'title': 'Sunday hike',
  'description': 'An easy hike with a picnic on top.',
  'category': {'id': 'category-1', 'name': 'Hiking'},
  'languages': ['kk', 'xx', 'en'],
  'start_at': '2026-12-05T08:00:00Z',
  'end_at': '2026-12-05T11:00:00Z',
  'location': {
    'address': _address('Kok-Zhailau, Almaty', 43.2, 77),
    'city': {'id': 'city-1', 'name': 'Almaty'},
    'place': {'place_id': 'place-1', 'name': 'Kok-Zhailau'},
  },
  'capacity': 12,
  'joined_count': 5,
  'join_policy': 'approval',
  ...more,
};

api.EventEditView _read(Map<String, Object?> json) =>
    api.EventEditView.fromJson(json);

Map<String, Object?> _update(EventDraft draft, {String? cityId = 'city-1'}) =>
    draft.toUpdateRequest(cityId: cityId).toJson();

void main() {
  group('the organizer view as a Draft (BRQ-04 S2)', () {
    test('reads the values, the city and the joined count', () {
      final snapshot = _read(_view()).toSnapshot();

      expect(snapshot.cityId, 'city-1');
      expect(snapshot.joinedCount, 5);
      final draft = snapshot.draft;
      expect(draft.visibility, DraftVisibility.private);
      expect(draft.title, 'Sunday hike');
      expect(draft.categoryId, 'category-1');
      expect(draft.startAt, DateTime.utc(2026, 12, 5, 8));
      expect(draft.endAt, DateTime.utc(2026, 12, 5, 11));
      expect(draft.capacity, 12);
      expect(draft.joinPolicy, DraftJoinPolicy.approval);
      expect(draft.clientDraftId, isNull);
      expect(draft.savedAt, isNull);
    });

    test('an unknown language is left out', () {
      final draft = _read(_view()).toSnapshot().draft;

      expect(draft.languages, {DraftLanguage.kk, DraftLanguage.en});
    });

    test('a catalog place keeps its id and name', () {
      final location = _read(_view()).toSnapshot().draft.location;

      expect(
        location,
        const DraftLocation(
          address: 'Kok-Zhailau, Almaty',
          placeId: 'place-1',
          placeName: 'Kok-Zhailau',
          latitude: 43.2,
          longitude: 77,
        ),
      );
    });

    test('an address without a place has no place id', () {
      final view = _view(
        more: {
          'location': {'address': _address('Abay 10', 43.3, 76.9)},
        },
      );

      final snapshot = _read(view).toSnapshot();

      expect(snapshot.cityId, isNull);
      expect(snapshot.draft.location?.placeId, isNull);
      expect(snapshot.draft.location?.hasPoint, isTrue);
    });

    test('the meeting point is read with its note', () {
      final view = _view(
        more: {
          'meeting_point': {
            'address': _address('Parking by Medeu, 09:40', 43.15, 77.06),
            'note': 'By the sign',
          },
        },
      );

      expect(
        _read(view).toSnapshot().draft.meetingPoint,
        const DraftMeetingPoint(
          address: 'Parking by Medeu, 09:40',
          latitude: 43.15,
          longitude: 77.06,
          note: 'By the sign',
        ),
      );
    });

    test('the cost outside the app is read (A4)', () {
      final view = _view(
        more: {
          'attributes': {
            'skill_level': 'beginner',
            'equipment': 'Water',
            'cost_outside': {
              'amount_kzt': 2500,
              'covers': 'Entry ticket',
              'how_paid': 'Cash',
            },
          },
        },
      );

      final draft = _read(view).toSnapshot().draft;

      expect(draft.skillLevel, DraftSkillLevel.beginner);
      expect(draft.equipment, 'Water');
      expect(
        draft.costOutside,
        const DraftCostOutside(
          amountKzt: 2500,
          covers: 'Entry ticket',
          howPaid: 'Cash',
        ),
      );
    });

    test('a cost with no way of paying has an empty one', () {
      final view = _view(
        more: {
          'attributes': {
            'cost_outside': {
              'amount_kzt': 0,
              'covers': 'Entry',
              'how_paid': null,
            },
          },
        },
      );

      expect(
        _read(view).toSnapshot().draft.costOutside,
        const DraftCostOutside(amountKzt: 0, covers: 'Entry'),
      );
    });

    test('no attributes read as no cost, no level, no equipment', () {
      final draft = _read(_view()).toSnapshot().draft;

      expect(draft.costOutside, isNull);
      expect(draft.skillLevel, isNull);
      expect(draft.equipment, isEmpty);
    });

    test('a restriction is read with its justification', () {
      final view = _view(
        more: {
          'restriction': {
            'age_min': 21,
            'age_max': 35,
            'gender': 'female',
            'justification': 'comfort_and_trust_in_group',
          },
        },
      );

      expect(
        _read(view).toSnapshot().draft.restriction,
        const DraftRestriction(
          ageMin: 21,
          ageMax: 35,
          gender: DraftGender.female,
          justification: DraftJustification.comfortAndTrust,
        ),
      );
    });

    test('photos keep their media id; one description is shared', () {
      final view = _view(
        more: {
          'photos': [
            {'media_id': 'm-1', 'url': 'https://x/1.jpg', 'alt_text': ' '},
            {'url': 'https://x/legacy.jpg'},
            {
              'media_id': 'm-2',
              'url': 'https://x/2.jpg',
              'alt_text': ' Summit ',
            },
          ],
        },
      );

      final draft = _read(view).toSnapshot().draft;

      expect(draft.photos, const [
        DraftPhoto(mediaId: 'm-1', url: 'https://x/1.jpg'),
        DraftPhoto(mediaId: 'm-2', url: 'https://x/2.jpg'),
      ]);
      expect(draft.photosAltText, 'Summit');
    });

    test('a view with nothing optional reads as an empty Draft', () {
      final snapshot = _read({'event_id': 'e-1', 'state': 'published'})
          .toSnapshot();

      expect(snapshot.joinedCount, 0);
      expect(snapshot.cityId, isNull);
      expect(snapshot.draft.location, isNull);
      expect(snapshot.draft.title, isEmpty);
      expect(snapshot.draft.joinPolicy, DraftJoinPolicy.open);
    });

    test('an unknown type reads as unset', () {
      final snapshot = _read(_view(more: {'type': 'secret'})).toSnapshot();

      expect(snapshot.draft.visibility, isNull);
    });
  });

  group('the update request (BRQ-04 S2)', () {
    test('carries the city, the UTC dates and the texts', () {
      final body = _update(
        validDraft().copyWith(
          title: ' Sunday hike ',
          description: ' An easy hike with a picnic on top. ',
        ),
      );

      expect(body['city_id'], 'city-1');
      expect(body['category_id'], 'category-1');
      expect(body['start_at'], '2026-12-05T08:00:00.000Z');
      expect(body['end_at'], '2026-12-05T11:00:00.000Z');
      expect(body['title'], 'Sunday hike');
      expect(body['description'], 'An easy hike with a picnic on top.');
      expect(body['languages'], ['ru']);
      expect(body['capacity'], 8);
    });

    test('a catalog place is sent by its id only', () {
      final location = _map(_update(validDraft())['location']);

      expect(location['place_id'], 'place-1');
      expect(location['address'], isNull);
    });

    test('a typed address with a point is sent with it', () {
      final location = _map(
        _update(
          validDraft().copyWith(
            location: const DraftLocation(
              address: 'Abay 10',
              latitude: 43.2,
              longitude: 76.9,
            ),
          ),
        )['location'],
      );

      final address = _map(location['address']);
      expect(location['place_id'], isNull);
      expect(address['text'], 'Abay 10');
      expect(_map(address['point'])['lat'], 43.2);
    });

    test('a meeting point is sent as the address text at its own point', () {
      final meeting = _map(
        _update(
          validDraft().copyWith(
            meetingPoint: const DraftMeetingPoint(
              address: ' Parking by Medeu ',
              latitude: 43.15,
              longitude: 77.06,
            ),
          ),
        )['meeting_point'],
      );

      final address = _map(meeting['address']);
      expect(address['text'], 'Parking by Medeu');
      expect(_map(address['point'])['lat'], 43.15);
    });

    test('a meeting point without a point is sent at the location point', () {
      final meeting = _map(
        _update(
          validDraft().copyWith(
            meetingPoint: const DraftMeetingPoint(address: 'Parking'),
          ),
        )['meeting_point'],
      );

      final point = _map(_map(meeting['address'])['point']);
      expect(point['lat'], 43.2);
      expect(point['lng'], 77);
    });

    test('the cost outside the app is sent with trimmed texts (A4)', () {
      final attributes = _map(
        _update(
          validDraft().copyWith(
            costOutside: const DraftCostOutside(
              amountKzt: 3000,
              covers: ' Entry ',
              howPaid: ' Cash ',
            ),
          ),
        )['attributes'],
      );

      final cost = _map(attributes['cost_outside']);
      expect(cost['amount_kzt'], 3000);
      expect(cost['covers'], 'Entry');
      expect(cost['how_paid'], 'Cash');
    });

    test('the title and description travel as extra keys (S2.3)', () {
      final request = validDraft().toUpdateRequest(cityId: 'city-1');

      expect(request.additionalProperties['title'], 'Sunday hike');
      expect(
        request.additionalProperties['description'],
        'An easy hike with a picnic on top. Bring water.',
      );
    });

    test('a removed cost leaves no attributes when nothing else is set', () {
      final body = _update(validDraft().copyWith(costOutside: null));

      expect(body['attributes'], isNull);
    });

    test('a level alone keeps the attributes', () {
      final attributes = _map(
        _update(
          validDraft().copyWith(skillLevel: DraftSkillLevel.advanced),
        )['attributes'],
      );

      expect(attributes['skill_level'], 'advanced');
    });

    test('the one description of the photos is the alt text of each', () {
      final body = _update(
        validDraft().copyWith(
          photos: const [
            DraftPhoto(mediaId: 'm-1', url: 'u'),
            DraftPhoto(mediaId: 'm-2', url: 'u'),
          ],
          photosAltText: ' Summit ',
        ),
      );

      expect(body['photos'], [
        {'media_id': 'm-1', 'alt_text': 'Summit'},
        {'media_id': 'm-2', 'alt_text': 'Summit'},
      ]);
    });

    test('a restriction is sent with its justification', () {
      final restriction = _map(
        _update(
          validDraft().copyWith(
            restriction: const DraftRestriction(
              gender: DraftGender.male,
              justification: DraftJustification.comfortAndTrust,
            ),
          ),
        )['restriction'],
      );

      expect(restriction['gender'], 'male');
      expect(restriction['justification'], 'comfort_and_trust_in_group');
    });

    test('a missing city is not sent', () {
      expect(_update(validDraft(), cityId: null)['city_id'], isNull);
    });
  });
}
