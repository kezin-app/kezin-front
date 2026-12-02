import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/rules/almaty_time.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/event_editor_fixtures.dart';

void main() {
  Map<EventDraftField, EventDraftIssue> check(EventDraft draft) =>
      EventDraftRules.validate(draft, now: testNow);

  test('a valid Draft has no issues', () {
    expect(check(validDraft()), isEmpty);
  });

  test('an empty Draft lists every required field', () {
    expect(check(const EventDraft()).keys, {
      EventDraftField.visibility,
      EventDraftField.title,
      EventDraftField.description,
      EventDraftField.category,
      EventDraftField.startAt,
      EventDraftField.endAt,
      EventDraftField.location,
      EventDraftField.capacity,
      EventDraftField.languages,
    });
    expect(
      check(const EventDraft()).values.toSet(),
      {EventDraftIssue.required},
    );
  });

  group('text lengths (R3)', () {
    test('title: 4 too short, 5 and 80 valid, 81 too long', () {
      EventDraftIssue? title(int length) => check(
        validDraft().copyWith(title: 'a' * length),
      )[EventDraftField.title];
      expect(title(4), EventDraftIssue.tooShort);
      expect(title(5), isNull);
      expect(title(80), isNull);
      expect(title(81), EventDraftIssue.tooLong);
    });

    test('description: 19 too short, 20 and 2000 valid, 2001 too long', () {
      EventDraftIssue? description(int length) => check(
        validDraft().copyWith(description: 'a' * length),
      )[EventDraftField.description];
      expect(description(19), EventDraftIssue.tooShort);
      expect(description(20), isNull);
      expect(description(2000), isNull);
      expect(description(2001), EventDraftIssue.tooLong);
    });

    test('surrounding spaces do not count', () {
      expect(
        check(validDraft().copyWith(title: '  abcd  '))[EventDraftField.title],
        EventDraftIssue.tooShort,
      );
    });
  });

  group('times (R2, AC2)', () {
    test(
      'a start in the past is refused, one within 60 minutes is allowed',
      () {
        expect(
          check(
            validDraft().copyWith(
              startAt: testNow.subtract(const Duration(minutes: 1)),
            ),
          )[EventDraftField.startAt],
          EventDraftIssue.startInPast,
        );
        expect(
          check(
            validDraft().copyWith(
              startAt: testNow.add(const Duration(minutes: 30)),
              endAt: testNow.add(const Duration(hours: 2)),
            ),
          ),
          isEmpty,
        );
      },
    );

    test('an end that is not after the start is an error on the end', () {
      final start = validDraft().startAt;
      expect(
        check(validDraft().copyWith(endAt: start))[EventDraftField.endAt],
        EventDraftIssue.endNotAfterStart,
      );
      expect(
        check(
          validDraft().copyWith(
            endAt: start?.subtract(const Duration(hours: 1)),
          ),
        ).keys,
        {EventDraftField.endAt},
      );
    });
  });

  group('location (R6, S7)', () {
    test('a blank address is required', () {
      expect(
        check(
          validDraft().copyWith(location: const DraftLocation(address: ' ')),
        )[EventDraftField.location],
        EventDraftIssue.required,
      );
    });

    test('an address typed without a point is kept but needs a point', () {
      expect(
        check(
          validDraft().copyWith(
            location: const DraftLocation(address: 'Abay 10'),
          ),
        ).keys,
        {EventDraftField.location},
      );
    });

    test('a meeting point note over 200 characters is refused', () {
      expect(
        check(
          validDraft().copyWith(
            meetingPoint: DraftMeetingPoint(address: 'Gate', note: 'a' * 201),
          ),
        ),
        {EventDraftField.meetingPoint: EventDraftIssue.tooLong},
      );
    });
  });

  group('photos (R7, A17, AC15)', () {
    const described = DraftPhoto(mediaId: 'm-1', url: 'u', altText: 'Summit');

    test('described photos are valid', () {
      expect(check(validDraft().copyWith(photos: [described])), isEmpty);
    });

    test('a photo without a description blocks publication', () {
      expect(
        check(
          validDraft().copyWith(
            photos: [
              described,
              const DraftPhoto(mediaId: 'm-2', url: 'u'),
            ],
          ),
        ),
        {EventDraftField.photos: EventDraftIssue.required},
      );
    });

    test('a blank description counts as none', () {
      expect(
        check(
          validDraft().copyWith(
            photos: [const DraftPhoto(mediaId: 'm-2', url: 'u', altText: '  ')],
          ),
        )[EventDraftField.photos],
        EventDraftIssue.required,
      );
    });

    test('a description over 120 characters is too long', () {
      expect(
        check(
          validDraft().copyWith(
            photos: [
              DraftPhoto(mediaId: 'm-2', url: 'u', altText: 'a' * 121),
            ],
          ),
        )[EventDraftField.photos],
        EventDraftIssue.tooLong,
      );
    });
  });

  test('an address without a map point needs one to publish', () {
    expect(
      check(
        validDraft().copyWith(
          location: const DraftLocation(address: 'Abay 10'),
        ),
      ),
      {EventDraftField.location: EventDraftIssue.pointMissing},
    );
    expect(
      check(
        validDraft().copyWith(
          location: const DraftLocation(
            address: 'Abay 10',
            latitude: 43.2,
            longitude: 76.9,
          ),
        ),
      ),
      isEmpty,
    );
  });

  test('a new client draft id is a version-4 uuid, each different', () {
    final id = newClientDraftId();
    expect(
      id,
      matches(
        RegExp(
          // A uuid pattern cannot be split.
          // ignore: lines_longer_than_80_chars
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
    expect(newClientDraftId(), isNot(id));
  });

  test('capacity below 2 is refused (R4)', () {
    expect(
      check(validDraft().copyWith(capacity: 1))[EventDraftField.capacity],
      EventDraftIssue.capacityBelowTwo,
    );
    expect(check(validDraft().copyWith(capacity: 2)), isEmpty);
  });

  test('no event language is refused (Q-EVENT-LANG)', () {
    expect(
      check(validDraft().copyWith(languages: {}))[EventDraftField.languages],
      EventDraftIssue.required,
    );
  });

  group('restriction (R5, AC4)', () {
    EventDraft withRestriction(DraftRestriction restriction) =>
        validDraft().copyWith(restriction: restriction);

    test('a justified age range is valid', () {
      expect(
        check(
          withRestriction(
            const DraftRestriction(
              ageMin: 18,
              ageMax: 35,
              justification: DraftJustification.ageAppropriate,
            ),
          ),
        ),
        isEmpty,
      );
    });

    test('without a justification it is an error on the justification', () {
      expect(
        check(
          withRestriction(const DraftRestriction(gender: DraftGender.female)),
        ),
        {EventDraftField.justification: EventDraftIssue.justificationRequired},
      );
    });

    test('a minimum below 18 is an error on the minimum', () {
      expect(
        check(
          withRestriction(
            const DraftRestriction(
              ageMin: 17,
              justification: DraftJustification.venueOrLegal,
            ),
          ),
        ),
        {EventDraftField.ageMin: EventDraftIssue.ageBelowEighteen},
      );
    });

    test('a maximum below the minimum is an error on the maximum', () {
      expect(
        check(
          withRestriction(
            const DraftRestriction(
              ageMin: 30,
              ageMax: 25,
              justification: DraftJustification.venueOrLegal,
            ),
          ),
        ),
        {EventDraftField.ageMax: EventDraftIssue.ageRangeInverted},
      );
    });

    test('a restriction without any criterion is an error', () {
      expect(
        check(
          withRestriction(
            const DraftRestriction(
              justification: DraftJustification.venueOrLegal,
            ),
          ),
        ),
        {EventDraftField.restriction: EventDraftIssue.restrictionEmpty},
      );
    });
  });

  group('normalize (A5, AC3)', () {
    test('a Public Event for 2 people with Open policy becomes Approval', () {
      final normalized = EventDraftRules.normalize(
        validDraft().copyWith(capacity: 2),
      );
      expect(normalized.joinPolicy, DraftJoinPolicy.approval);
      expect(normalized.joinPolicyAdjusted, isTrue);
    });

    test('a Private Event for 2 people keeps Open', () {
      final draft = validDraft().copyWith(
        visibility: DraftVisibility.private,
        capacity: 2,
      );
      expect(EventDraftRules.normalize(draft), draft);
    });

    test('the explanation falls once the capacity grows', () {
      final adjusted = EventDraftRules.normalize(
        validDraft().copyWith(capacity: 2),
      );
      final grown = EventDraftRules.normalize(adjusted.copyWith(capacity: 5));
      expect(grown.joinPolicyAdjusted, isFalse);
      expect(grown.joinPolicy, DraftJoinPolicy.approval);
    });

    test('choosing Open again at 2 people is switched back', () {
      final adjusted = EventDraftRules.normalize(
        validDraft().copyWith(capacity: 2),
      );
      final again = EventDraftRules.normalize(
        adjusted.copyWith(joinPolicy: DraftJoinPolicy.open),
      );
      expect(again.joinPolicy, DraftJoinPolicy.approval);
    });
  });

  group('Almaty time', () {
    test('is UTC+5 both ways', () {
      final utc = DateTime.utc(2026, 12, 5, 8);
      final wall = toAlmatyWallTime(utc);
      expect(wall, DateTime(2026, 12, 5, 13));
      expect(fromAlmatyWallTime(wall), utc);
    });
  });
}
