import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_save_check.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_draft_invalid_failure.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/check_event_save_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/event_editor_fixtures.dart';

void main() {
  final useCase = CheckEventSaveUseCase();
  final original = validDraft();

  Future<EventSaveCheck> check(
    EventDraft draft, {
    int joinedCount = 0,
    EventDraft? from,
  }) async => (await useCase(
    CheckEventSaveParams(
      draft: draft,
      original: from ?? original,
      joinedCount: joinedCount,
      now: testNow,
    ),
  )).getOrElse(() => throw StateError('failed'));

  group('invalid edits (BRQ-04 S2, A9)', () {
    test('a Draft that breaks a rule is EventDraftInvalidFailure', () async {
      final result = await useCase(
        CheckEventSaveParams(
          draft: original.copyWith(title: 'abc'),
          original: original,
          joinedCount: 0,
          now: testNow,
        ),
      );

      final failure = result.swap().getOrElse(() => throw StateError('ok'));
      expect(failure, isA<EventDraftInvalidFailure>());
      expect(
        (failure as EventDraftInvalidFailure).issues,
        {EventDraftField.title: EventDraftIssue.tooShort},
      );
    });

    test('a capacity below the joined count is refused (A9, AC6)', () async {
      final result = await useCase(
        CheckEventSaveParams(
          draft: original.copyWith(capacity: 3),
          original: original,
          joinedCount: 5,
          now: testNow,
        ),
      );

      final failure = result.swap().getOrElse(() => throw StateError('ok'));
      expect(
        (failure as EventDraftInvalidFailure).issues,
        {EventDraftField.capacity: EventDraftIssue.capacityBelowJoined},
      );
    });

    test('an edit of an event whose start passed is refused (R2)', () async {
      final started = original.copyWith(
        startAt: testNow.subtract(const Duration(hours: 1)),
      );

      final result = await useCase(
        CheckEventSaveParams(
          draft: started,
          original: started,
          joinedCount: 0,
          now: testNow,
        ),
      );

      expect(
        result.swap().getOrElse(() => throw StateError('ok')),
        isA<EventDraftInvalidFailure>(),
      );
    });
  });

  group('what the Organizer must confirm (BRQ-04 R8, A8, AC5)', () {
    test('a change of the title needs no confirmation', () async {
      final result = await check(
        original.copyWith(title: 'A different title'),
        joinedCount: 4,
      );

      expect(result.notifiesParticipants, isFalse);
      expect(result.withinTwoHours, isFalse);
      expect(result.isClear, isTrue);
      expect(result.joinedCount, 4);
    });

    test('a new start notifies the participants', () async {
      final result = await check(
        original.copyWith(
          startAt: original.startAt?.add(const Duration(hours: 1)),
          endAt: original.endAt?.add(const Duration(hours: 1)),
        ),
        joinedCount: 4,
      );

      expect(result.notifiesParticipants, isTrue);
      expect(result.isClear, isFalse);
    });

    test('a new place notifies the participants', () async {
      final result = await check(
        original.copyWith(
          location: const DraftLocation(
            address: 'Abay 10',
            latitude: 43.2,
            longitude: 76.9,
          ),
        ),
      );

      expect(result.notifiesParticipants, isTrue);
    });

    test('a new meeting point notifies the participants', () async {
      final result = await check(
        original.copyWith(
          meetingPoint: const DraftMeetingPoint(address: 'By the gate'),
        ),
      );

      expect(result.notifiesParticipants, isTrue);
    });

    test('less than two hours to the start with people joined (A8)', () async {
      final soon = original.copyWith(
        startAt: testNow.add(const Duration(hours: 1, minutes: 30)),
        endAt: testNow.add(const Duration(hours: 4)),
      );

      final result = await check(
        soon.copyWith(title: 'A different title'),
        from: soon,
        joinedCount: 2,
      );

      expect(result.withinTwoHours, isTrue);
      expect(result.notifiesParticipants, isFalse);
      expect(result.isClear, isFalse);
    });

    test('the start people know is the original one (A8)', () async {
      final soon = original.copyWith(
        startAt: testNow.add(const Duration(minutes: 30)),
        endAt: testNow.add(const Duration(hours: 4)),
      );

      final result = await check(
        soon.copyWith(
          startAt: testNow.add(const Duration(days: 2)),
          endAt: testNow.add(const Duration(days: 2, hours: 3)),
        ),
        from: soon,
        joinedCount: 2,
      );

      expect(result.withinTwoHours, isTrue);
      expect(result.notifiesParticipants, isTrue);
    });

    test('nobody joined means no late edit (A8)', () async {
      final soon = original.copyWith(
        startAt: testNow.add(const Duration(minutes: 30)),
        endAt: testNow.add(const Duration(hours: 4)),
      );

      final result = await check(soon, from: soon);

      expect(result.withinTwoHours, isFalse);
      expect(result.isClear, isTrue);
    });
  });
}
