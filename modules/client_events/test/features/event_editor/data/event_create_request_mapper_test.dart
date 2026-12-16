import 'package:client_events/src/features/event_editor/data/mappers/event_create_request_mapper.dart';
import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/event_editor_fixtures.dart';

Map<String, Object?> _map(Object? value) =>
    value is Map<String, Object?> ? value : <String, Object?>{};

Map<String, Object?> _body(EventDraft draft) =>
    draft.toCreateRequest(cityId: 'city-1').toJson();

void main() {
  group('cost outside the app (BRQ-04 A4)', () {
    test('is sent in the attributes with trimmed texts', () {
      final body = _body(
        validDraft().copyWith(
          costOutside: const DraftCostOutside(
            amountKzt: 2500,
            covers: ' Entry ticket ',
            howPaid: ' Cash on arrival ',
          ),
        ),
      );

      final cost = _map(_map(body['attributes'])['cost_outside']);
      expect(cost['amount_kzt'], 2500);
      expect(cost['covers'], 'Entry ticket');
      expect(cost['how_paid'], 'Cash on arrival');
    });

    test('with no way of paying it is sent as null', () {
      final body = _body(
        validDraft().copyWith(
          costOutside: const DraftCostOutside(amountKzt: 0, covers: 'Entry'),
        ),
      );

      final cost = _map(_map(body['attributes'])['cost_outside']);
      expect(cost['amount_kzt'], 0);
      expect(cost['how_paid'], isNull);
    });

    test('alone it is enough for the attributes to be sent', () {
      final body = _body(
        validDraft().copyWith(
          costOutside: const DraftCostOutside(amountKzt: 10, covers: 'Entry'),
        ),
      );

      final attributes = _map(body['attributes']);
      expect(attributes['skill_level'], isNull);
      expect(attributes['equipment'], isNull);
      expect(attributes['cost_outside'], isNotNull);
    });

    test('no cost, level or equipment sends no attributes', () {
      expect(_body(validDraft())['attributes'], isNull);
    });
  });

  group('meeting point as one text (BRQ-04 R6, AC30)', () {
    test('is sent as the address text at its own point', () {
      final body = _body(
        validDraft().copyWith(
          meetingPoint: const DraftMeetingPoint(
            address: ' Parking by Medeu, 09:40 ',
            latitude: 43.15,
            longitude: 77.06,
          ),
        ),
      );

      final meeting = _map(body['meeting_point']);
      final address = _map(meeting['address']);
      expect(address['text'], 'Parking by Medeu, 09:40');
      expect(_map(address['point'])['lat'], 43.15);
      expect(_map(address['point'])['lng'], 77.06);
      expect(meeting['note'], isNull);
    });

    test('without a point of its own it is sent at the location point', () {
      final body = _body(
        validDraft().copyWith(
          meetingPoint: const DraftMeetingPoint(address: 'Parking by Medeu'),
        ),
      );

      final point = _map(_map(_map(body['meeting_point'])['address'])['point']);
      expect(point['lat'], 43.2);
      expect(point['lng'], 77);
    });

    test('a note is trimmed and a blank one is not sent', () {
      final withNote = _body(
        validDraft().copyWith(
          meetingPoint: const DraftMeetingPoint(
            address: 'Gate',
            note: ' by the sign ',
          ),
        ),
      );
      final blank = _body(
        validDraft().copyWith(
          meetingPoint: const DraftMeetingPoint(address: 'Gate', note: '  '),
        ),
      );

      expect(_map(withNote['meeting_point'])['note'], 'by the sign');
      expect(_map(blank['meeting_point'])['note'], isNull);
    });

    test('no meeting point is sent as null', () {
      expect(_body(validDraft())['meeting_point'], isNull);
    });
  });

  group('the event', () {
    test('a catalog place is sent by its id only', () {
      final location = _map(_body(validDraft())['location']);

      expect(location['place_id'], 'place-1');
      expect(location['address'], isNull);
    });

    test('a typed address is sent with its point', () {
      final location = _map(
        _body(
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
      expect(_map(address['point'])['lng'], 76.9);
    });

    test('the dates are UTC and the texts trimmed', () {
      final body = _body(
        validDraft().copyWith(
          clientDraftId: 'draft-1',
          title: '  Sunday hike ',
          description: ' An easy hike with a picnic on top. ',
        ),
      );

      expect(body['client_draft_id'], 'draft-1');
      expect(body['city_id'], 'city-1');
      expect(body['title'], 'Sunday hike');
      expect(body['description'], 'An easy hike with a picnic on top.');
      expect(body['start_at'], '2026-12-05T08:00:00.000Z');
      expect(body['end_at'], '2026-12-05T11:00:00.000Z');
      expect(body['type'], 'public');
      expect(body['languages'], ['ru']);
    });

    test('the one description of the photos is the alt text of each', () {
      final body = _body(
        validDraft().copyWith(
          photos: const [
            DraftPhoto(mediaId: 'm-1', url: 'u', filename: 'a.jpg'),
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
        _body(
          validDraft().copyWith(
            restriction: const DraftRestriction(
              ageMin: 21,
              gender: DraftGender.female,
              justification: DraftJustification.venueOrLegal,
            ),
          ),
        )['restriction'],
      );

      expect(restriction['age_min'], 21);
      expect(restriction['gender'], 'female');
      expect(restriction['justification'], 'venue_or_legal_requirement');
    });
  });
}
