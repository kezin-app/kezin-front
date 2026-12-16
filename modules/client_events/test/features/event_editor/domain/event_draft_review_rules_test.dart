import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_editor_block.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/event_editor_fixtures.dart';

void main() {
  group('emptyRequired (BRQ-04 R20, R21, AC26, AC27)', () {
    EventDraft acTwentySix({DraftVisibility? visibility}) => EventDraft(
      visibility: visibility,
      title: 'Sunday hike',
      categoryId: 'category-1',
      startAt: DateTime.utc(2026, 12, 5, 8),
      endAt: DateTime.utc(2026, 12, 5, 10),
      languages: const {DraftLanguage.ru},
    );

    test('a new event has seven values to fill, the language is prefilled', () {
      final draft = EventDraftRules.fresh(languageCode: 'ru');

      expect(EventDraftRules.emptyRequired(draft), 7);
    });

    test('a new event in an unknown language has eight', () {
      final draft = EventDraftRules.fresh(languageCode: 'de');

      expect(EventDraftRules.emptyRequired(draft), 8);
    });

    test('type, title, category and date filled leaves 3 (AC26)', () {
      final draft = acTwentySix(visibility: DraftVisibility.public);

      expect(EventDraftRules.emptyRequired(draft), 3);
    });

    test('without a type the counter is one more (AC27)', () {
      expect(EventDraftRules.emptyRequired(acTwentySix()), 4);
    });

    test('a date needs both the start and the end', () {
      final draft = acTwentySix(
        visibility: DraftVisibility.public,
      ).copyWith(endAt: null);

      expect(EventDraftRules.emptyRequired(draft), 4);
    });

    test('a blank title or description counts as empty', () {
      final draft = validDraft().copyWith(title: '   ', description: '  ');

      expect(EventDraftRules.emptyRequired(draft), 2);
    });

    test('a complete Draft with no photos and no extras has none (AC26)', () {
      expect(EventDraftRules.emptyRequired(validDraft()), 0);
    });
  });

  group('language of a new event (BRQ-04 R17, AC23)', () {
    test('Russian, Kazakh and English are prefilled', () {
      expect(EventDraftRules.defaultLanguages('ru'), {DraftLanguage.ru});
      expect(EventDraftRules.defaultLanguages('kk'), {DraftLanguage.kk});
      expect(EventDraftRules.defaultLanguages('en'), {DraftLanguage.en});
    });

    test('an unknown locale prefills nothing', () {
      expect(EventDraftRules.defaultLanguages('de'), isEmpty);
      expect(EventDraftRules.defaultLanguages(''), isEmpty);
    });

    test('"other" is not a UI language and prefills nothing', () {
      expect(EventDraftRules.defaultLanguages('other'), isEmpty);
    });

    test('a fresh Draft has the language, no type, the place (R21, AC27)', () {
      const place = DraftLocation(
        address: 'Almaty, Kok-Zhailau',
        placeId: 'p-1',
        placeName: 'Kok-Zhailau',
        latitude: 43.1,
        longitude: 77.1,
      );

      final draft = EventDraftRules.fresh(languageCode: 'kk', location: place);

      expect(draft.languages, {DraftLanguage.kk});
      expect(draft.visibility, isNull);
      expect(draft.location, place);
    });
  });

  group('join policy for two people (BRQ-04 A5, AC3)', () {
    final adjusted = EventDraftRules.normalize(
      validDraft().copyWith(capacity: 2),
    );

    test('a public event for two with Open switches to Approval', () {
      expect(adjusted.joinPolicy, DraftJoinPolicy.approval);
      expect(adjusted.joinPolicyAdjusted, isTrue);
    });

    test('the flag falls when the capacity changes', () {
      final grown = EventDraftRules.normalize(adjusted.copyWith(capacity: 3));

      expect(grown.joinPolicyAdjusted, isFalse);
      expect(grown.joinPolicy, DraftJoinPolicy.approval);
    });

    test('the flag falls when the event becomes private', () {
      final private = EventDraftRules.normalize(
        adjusted.copyWith(visibility: DraftVisibility.private),
      );

      expect(private.joinPolicyAdjusted, isFalse);
    });

    test('an event for more than two keeps Open', () {
      final draft = validDraft().copyWith(capacity: 3);

      expect(EventDraftRules.normalize(draft), draft);
    });

    test('a Draft that chose Approval itself has no flag', () {
      final draft = validDraft().copyWith(
        capacity: 2,
        joinPolicy: DraftJoinPolicy.approval,
      );

      expect(EventDraftRules.normalize(draft).joinPolicyAdjusted, isFalse);
    });
  });

  group('moderator review (BRQ-04 S5.4, AC10)', () {
    test('a public event for two people is reviewed', () {
      expect(
        EventDraftRules.needsModeratorReview(
          validDraft().copyWith(capacity: 2),
        ),
        isTrue,
      );
    });

    test('a private event for two people is not', () {
      expect(
        EventDraftRules.needsModeratorReview(
          validDraft().copyWith(
            visibility: DraftVisibility.private,
            capacity: 2,
          ),
        ),
        isFalse,
      );
    });

    test('a gender restriction is reviewed', () {
      expect(
        EventDraftRules.needsModeratorReview(
          validDraft().copyWith(
            restriction: const DraftRestriction(
              gender: DraftGender.female,
              justification: DraftJustification.comfortAndTrust,
            ),
          ),
        ),
        isTrue,
      );
    });

    test('an age restriction alone is not', () {
      expect(
        EventDraftRules.needsModeratorReview(
          validDraft().copyWith(
            restriction: const DraftRestriction(
              ageMin: 25,
              justification: DraftJustification.ageAppropriate,
            ),
          ),
        ),
        isFalse,
      );
    });

    test('an ordinary event is not', () {
      expect(EventDraftRules.needsModeratorReview(validDraft()), isFalse);
    });
  });

  group('review of a Draft', () {
    test('a valid Draft has no issues and nothing to fill', () {
      final review = EventDraftRules.review(validDraft(), now: testNow);

      expect(review.issues, isEmpty);
      expect(review.emptyRequired, 0);
      expect(review.needsModeratorReview, isFalse);
      expect(review.startsWithinHour, isFalse);
      expect(review.restrictionLocked, isFalse);
      expect(review.joinedCount, 0);
    });

    test('the review carries the issues, the counter and the review flag', () {
      final draft = validDraft().copyWith(title: 'abc', capacity: 2);

      final review = EventDraftRules.review(draft, now: testNow);

      expect(review.issues, {EventDraftField.title: EventDraftIssue.tooShort});
      expect(review.needsModeratorReview, isTrue);
      expect(review.blocksWithIssues, [EventEditorBlock.header]);
      expect(
        review.issuesOf(EventEditorBlock.header).keys,
        {EventDraftField.title},
      );
      expect(review.issuesOf(EventEditorBlock.when), isEmpty);
    });

    test('a start less than an hour away is flagged (A3)', () {
      final draft = validDraft().copyWith(
        startAt: testNow.add(const Duration(minutes: 59)),
        endAt: testNow.add(const Duration(hours: 3)),
      );

      expect(
        EventDraftRules.review(draft, now: testNow).startsWithinHour,
        isTrue,
      );
    });

    test('a start exactly an hour away is not flagged (A3)', () {
      final draft = validDraft().copyWith(
        startAt: testNow.add(const Duration(hours: 1)),
        endAt: testNow.add(const Duration(hours: 3)),
      );

      expect(
        EventDraftRules.review(draft, now: testNow).startsWithinHour,
        isFalse,
      );
    });

    test('a start that has passed is not flagged as soon (A3)', () {
      final draft = validDraft().copyWith(
        startAt: testNow.subtract(const Duration(minutes: 5)),
      );

      final review = EventDraftRules.review(draft, now: testNow);

      expect(review.startsWithinHour, isFalse);
      expect(review.issues[EventDraftField.startAt], isNotNull);
    });
  });

  group('edit of a published event (BRQ-04 A9, AC6)', () {
    test('capacity below the people who joined is capacityBelowJoined', () {
      final issues = EventDraftRules.validate(
        validDraft().copyWith(capacity: 5),
        now: testNow,
        joinedCount: 8,
      );

      expect(issues, {
        EventDraftField.capacity: EventDraftIssue.capacityBelowJoined,
      });
    });

    test('the Organizer takes one place of the capacity (D-4)', () {
      Map<EventDraftField, EventDraftIssue> validate(int capacity) =>
          EventDraftRules.validate(
            validDraft().copyWith(capacity: capacity),
            now: testNow,
            joinedCount: 8,
          );

      expect(validate(8), {
        EventDraftField.capacity: EventDraftIssue.capacityBelowJoined,
      });
      expect(validate(9), isEmpty);
    });

    test('capacity below two wins over the floor of the joined', () {
      final issues = EventDraftRules.validate(
        validDraft().copyWith(capacity: 1),
        now: testNow,
        joinedCount: 8,
      );

      expect(
        issues[EventDraftField.capacity],
        EventDraftIssue.capacityBelowTwo,
      );
    });

    test('a new event has no floor', () {
      expect(
        EventDraftRules.validate(
          validDraft().copyWith(capacity: 2),
          now: testNow,
        ),
        isEmpty,
      );
    });

    test('a restriction cannot be added after people joined', () {
      final original = validDraft();

      final review = EventDraftRules.review(
        original,
        now: testNow,
        joinedCount: 3,
        original: original,
      );

      expect(review.restrictionLocked, isTrue);
      expect(review.joinedCount, 3);
    });

    test('an event that already has a restriction is not locked', () {
      final original = validDraft().copyWith(
        restriction: const DraftRestriction(
          ageMin: 21,
          justification: DraftJustification.ageAppropriate,
        ),
      );

      final review = EventDraftRules.review(
        original,
        now: testNow,
        joinedCount: 3,
        original: original,
      );

      expect(review.restrictionLocked, isFalse);
    });

    test('an event nobody joined is not locked', () {
      final original = validDraft();

      final review = EventDraftRules.review(
        original,
        now: testNow,
        original: original,
      );

      expect(review.restrictionLocked, isFalse);
    });
  });

  group('late edit (BRQ-04 A8)', () {
    EventDraft startingIn(Duration time) =>
        validDraft().copyWith(startAt: testNow.add(time));

    test('within two hours with people joined is late', () {
      expect(
        EventDraftRules.isLateEdit(
          startingIn(const Duration(hours: 1, minutes: 59)),
          now: testNow,
          joinedCount: 1,
        ),
        isTrue,
      );
    });

    test('exactly two hours ahead is not late', () {
      expect(
        EventDraftRules.isLateEdit(
          startingIn(const Duration(hours: 2)),
          now: testNow,
          joinedCount: 1,
        ),
        isFalse,
      );
    });

    test('with nobody joined it is never late', () {
      expect(
        EventDraftRules.isLateEdit(
          startingIn(const Duration(minutes: 30)),
          now: testNow,
          joinedCount: 0,
        ),
        isFalse,
      );
    });

    test('an event that has started is not late', () {
      expect(
        EventDraftRules.isLateEdit(
          startingIn(const Duration(minutes: -10)),
          now: testNow,
          joinedCount: 4,
        ),
        isFalse,
      );
    });

    test('an event with no start is not late', () {
      expect(
        EventDraftRules.isLateEdit(
          const EventDraft(),
          now: testNow,
          joinedCount: 4,
        ),
        isFalse,
      );
    });
  });

  group('cost outside the app (BRQ-04 A4)', () {
    Map<EventDraftField, EventDraftIssue> check(DraftCostOutside? cost) =>
        EventDraftRules.validate(
          validDraft().copyWith(costOutside: cost),
          now: testNow,
        );

    test('no cost is valid', () {
      expect(check(null), isEmpty);
    });

    test('an amount and what it covers are valid', () {
      expect(
        check(const DraftCostOutside(amountKzt: 2000, covers: 'Entry')),
        isEmpty,
      );
    });

    test('a free amount of zero is an amount', () {
      expect(
        check(const DraftCostOutside(amountKzt: 0, covers: 'Entry')),
        isEmpty,
      );
    });

    test('once stated, the amount is required', () {
      expect(check(const DraftCostOutside(covers: 'Entry')), {
        EventDraftField.costAmount: EventDraftIssue.required,
      });
    });

    test('once stated, what it covers is required', () {
      expect(check(const DraftCostOutside(amountKzt: 2000, covers: ' ')), {
        EventDraftField.costCovers: EventDraftIssue.required,
      });
    });

    test('an empty cost asks for both', () {
      expect(check(const DraftCostOutside()).keys, {
        EventDraftField.costAmount,
        EventDraftField.costCovers,
      });
    });

    test('what it covers and how it is paid are capped at 200', () {
      expect(
        check(
          DraftCostOutside(
            amountKzt: 1,
            covers: 'a' * 201,
            howPaid: 'b' * 201,
          ),
        ),
        {
          EventDraftField.costCovers: EventDraftIssue.tooLong,
          EventDraftField.costHowPaid: EventDraftIssue.tooLong,
        },
      );
      expect(
        check(
          DraftCostOutside(
            amountKzt: 1,
            covers: 'a' * 200,
            howPaid: 'b' * 200,
          ),
        ),
        isEmpty,
      );
    });
  });

  group('meeting point text (BRQ-04 R6, AC30)', () {
    test('a text of 200 characters is valid, 201 is too long', () {
      Map<EventDraftField, EventDraftIssue> check(int length) =>
          EventDraftRules.validate(
            validDraft().copyWith(
              meetingPoint: DraftMeetingPoint(address: 'a' * length),
            ),
            now: testNow,
          );

      expect(check(200), isEmpty);
      expect(check(201), {
        EventDraftField.meetingPoint: EventDraftIssue.tooLong,
      });
    });
  });

  group('a Draft with nothing in it', () {
    test('languages and the join policy flag do not make it kept', () {
      final draft = EventDraftRules.fresh(languageCode: 'en');

      expect(draft.isBlank, isTrue);
    });

    test('a cost or a photo alt text makes it kept', () {
      expect(
        const EventDraft(costOutside: DraftCostOutside()).isBlank,
        isFalse,
      );
      expect(const EventDraft(photosAltText: 'x').isBlank, isFalse);
    });
  });
}
