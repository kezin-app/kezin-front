import 'dart:convert';

import 'package:client_events/src/features/event_editor/data/mappers/event_draft_json.dart';
import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/event_editor_fixtures.dart';

EventDraft _roundTrip(EventDraft draft) {
  final json = jsonDecode(jsonEncode(draft.toJson())) as Map<String, Object?>;
  return EventDraftJson.fromJson(json);
}

void main() {
  group('round trip', () {
    test('the cost outside the app survives (BRQ-04 A4)', () {
      final draft = validDraft().copyWith(
        costOutside: const DraftCostOutside(
          amountKzt: 3000,
          covers: 'Entry and tea',
          howPaid: 'Kaspi transfer',
        ),
      );

      expect(_roundTrip(draft).costOutside, draft.costOutside);
    });

    test('a cost that is still being filled survives', () {
      final draft = validDraft().copyWith(
        costOutside: const DraftCostOutside(),
      );

      expect(_roundTrip(draft).costOutside, const DraftCostOutside());
    });

    test('no cost stays no cost', () {
      expect(_roundTrip(validDraft()).costOutside, isNull);
    });

    test('the save time survives, in UTC', () {
      final draft = validDraft().copyWith(
        savedAt: DateTime.utc(2026, 12, 1, 5, 30),
      );

      final read = _roundTrip(draft);

      expect(read.savedAt, DateTime.utc(2026, 12, 1, 5, 30));
      expect(read.savedAt?.isUtc, isTrue);
    });

    test('the filename and size of a photo survive (A17)', () {
      final draft = validDraft().copyWith(
        photos: const [
          DraftPhoto(
            mediaId: 'm-1',
            url: 'https://x/1.jpg',
            filename: 'summit.jpg',
            sizeBytes: 123456,
          ),
          DraftPhoto(mediaId: 'm-2', url: 'https://x/2.jpg'),
        ],
        photosAltText: 'The summit',
      );

      final read = _roundTrip(draft);

      expect(read.photos, draft.photos);
      expect(read.photos.first.filename, 'summit.jpg');
      expect(read.photos.first.sizeBytes, 123456);
      expect(read.photos.last.filename, isNull);
      expect(read.photosAltText, 'The summit');
    });

    test('the idempotency key and the policy flag survive', () {
      final draft = validDraft().copyWith(
        clientDraftId: 'k-1',
        capacity: 2,
        joinPolicy: DraftJoinPolicy.approval,
        joinPolicyAdjusted: true,
      );

      final read = _roundTrip(draft);

      expect(read.clientDraftId, 'k-1');
      expect(read.joinPolicy, DraftJoinPolicy.approval);
      expect(read.joinPolicyAdjusted, isTrue);
    });

    test('the dates are UTC instants', () {
      final read = _roundTrip(validDraft());

      expect(read.startAt, DateTime.utc(2026, 12, 5, 8));
      expect(read.endAt, DateTime.utc(2026, 12, 5, 11));
    });

    test('a location without a point and a meeting point survive', () {
      final draft = validDraft().copyWith(
        location: const DraftLocation(address: 'Abay 10'),
        meetingPoint: const DraftMeetingPoint(address: 'By the fountain'),
      );

      final read = _roundTrip(draft);

      expect(read.location, draft.location);
      expect(read.location?.hasPoint, isFalse);
      expect(read.meetingPoint, draft.meetingPoint);
    });

    test('a blank Draft is blank again', () {
      expect(_roundTrip(const EventDraft()), const EventDraft());
    });
  });

  group('a Draft kept by an earlier version', () {
    test('without a cost and a save time it reads as none', () {
      final read = EventDraftJson.fromJson(const {
        'title': 'Sunday hike',
        'visibility': 'public',
        'capacity': 8,
      });

      expect(read.title, 'Sunday hike');
      expect(read.visibility, DraftVisibility.public);
      expect(read.capacity, 8);
      expect(read.costOutside, isNull);
      expect(read.savedAt, isNull);
    });

    test('a photo without a filename and size reads without them', () {
      final read = EventDraftJson.fromJson(const {
        'photos': [
          {'media_id': 'm-1', 'url': 'https://x/1.jpg'},
        ],
      });

      expect(read.photos, const [
        DraftPhoto(mediaId: 'm-1', url: 'https://x/1.jpg'),
      ]);
    });

    test('a photo without an id or a url is dropped', () {
      final read = EventDraftJson.fromJson(const {
        'photos': [
          {'media_id': 'm-1'},
          {'url': 'https://x/1.jpg'},
          {'media_id': 'm-2', 'url': 'https://x/2.jpg'},
        ],
      });

      expect(read.photos.map((photo) => photo.mediaId), ['m-2']);
    });

    test('a description per photo becomes the shared one', () {
      final read = EventDraftJson.fromJson(const {
        'photos': [
          {'media_id': 'm-1', 'url': 'u', 'alt_text': ' '},
          {'media_id': 'm-2', 'url': 'u', 'alt_text': ' Summit '},
          {'media_id': 'm-3', 'url': 'u', 'alt_text': 'Other'},
        ],
      });

      expect(read.photosAltText, 'Summit');
    });

    test('an explicit shared description wins over a per-photo one', () {
      final read = EventDraftJson.fromJson(const {
        'photos_alt_text': 'Shared',
        'photos': [
          {'media_id': 'm-1', 'url': 'u', 'alt_text': 'Per photo'},
        ],
      });

      expect(read.photosAltText, 'Shared');
    });

    test('a cost without its optional keys reads with empty texts', () {
      final read = EventDraftJson.fromJson(const {
        'cost_outside': {'amount_kzt': 500},
      });

      expect(
        read.costOutside,
        const DraftCostOutside(amountKzt: 500),
      );
    });

    test('an unknown option value reads as unset', () {
      final read = EventDraftJson.fromJson(const {
        'visibility': 'hidden',
        'join_policy': 'whenever',
        'skill_level': 'expert',
        'languages': ['kk', 'xx'],
        'restriction': {'gender': 'other', 'justification': 'because'},
      });

      expect(read.visibility, isNull);
      expect(read.joinPolicy, DraftJoinPolicy.open);
      expect(read.skillLevel, isNull);
      expect(read.languages, {DraftLanguage.kk});
      expect(read.restriction?.gender, isNull);
      expect(read.restriction?.justification, isNull);
    });
  });

  test('a value of the wrong type throws, so the store drops it', () {
    expect(
      () => EventDraftJson.fromJson(const {'title': 5}),
      throwsA(isA<TypeError>()),
    );
  });
}
