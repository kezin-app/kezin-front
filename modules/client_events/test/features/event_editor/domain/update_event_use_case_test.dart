import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_edit_snapshot.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_update_result.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_capacity_below_participants_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_draft_invalid_failure.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_edit_repository.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/update_event_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/event_editor_fixtures.dart';

class _MockEdits extends Mock implements EventEditRepository {}

void main() {
  setUpAll(() => registerFallbackValue(const EventDraft()));

  test('a valid edit is saved with the event city', () async {
    final edits = _MockEdits();
    const saved = EventUpdateResult(
      hiddenPendingReview: false,
      participantsNotified: false,
    );
    when(
      () => edits.update('e-1', any(), cityId: 'city-1'),
    ).thenAnswer((_) async => const Right(saved));

    final result = await UpdateEventUseCase(edits)(
      UpdateEventParams(
        eventId: 'e-1',
        draft: validDraft(),
        cityId: 'city-1',
        now: testNow,
      ),
    );

    expect(result.getOrElse(() => throw StateError('failed')), saved);
  });

  test('an invalid edit sends nothing and lists the issues', () async {
    final edits = _MockEdits();

    final result = await UpdateEventUseCase(edits)(
      UpdateEventParams(
        eventId: 'e-1',
        draft: validDraft().copyWith(capacity: 1),
        cityId: null,
        now: testNow,
      ),
    );

    final failure = result.swap().getOrElse(() => throw StateError('ok'));
    expect(
      (failure as EventDraftInvalidFailure).issues[EventDraftField.capacity],
      EventDraftIssue.capacityBelowTwo,
    );
    verifyNever(() => edits.update(any(), any(), cityId: any(named: 'cityId')));
  });

  test('a capacity refusal reads the joined count again (A9)', () async {
    final edits = _MockEdits();
    when(() => edits.update('e-1', any(), cityId: null)).thenAnswer(
      (_) async => const Left(
        EventCapacityBelowParticipantsFailure(source: 'test'),
      ),
    );
    when(() => edits.load('e-1')).thenAnswer(
      (_) async => Right(
        EventEditSnapshot(
          draft: validDraft(),
          cityId: 'city-1',
          joinedCount: 7,
        ),
      ),
    );

    final result = await UpdateEventUseCase(edits)(
      UpdateEventParams(
        eventId: 'e-1',
        draft: validDraft(),
        cityId: null,
        now: testNow,
      ),
    );

    final failure = result.swap().getOrElse(() => throw StateError('ok'));
    expect((failure as EventCapacityBelowParticipantsFailure).joinedCount, 7);
  });

  group('changesScheduleOrPlace (BRQ-04 S2.2, AC5)', () {
    bool changed(EventDraft after) =>
        EventDraftRules.changesScheduleOrPlace(validDraft(), after);

    test('a time, place or meeting point change is a notice case', () {
      expect(
        changed(validDraft().copyWith(startAt: DateTime.utc(2026, 12, 6))),
        isTrue,
      );
      expect(
        changed(
          validDraft().copyWith(
            location: const DraftLocation(address: 'Elsewhere'),
          ),
        ),
        isTrue,
      );
      expect(
        changed(
          validDraft().copyWith(
            meetingPoint: const DraftMeetingPoint(address: 'Gate'),
          ),
        ),
        isTrue,
      );
    });

    test('text, capacity and photos are not', () {
      expect(
        changed(validDraft().copyWith(title: 'Other', capacity: 5)),
        isFalse,
      );
    });

    test('a meeting point note alone is not', () {
      final before = validDraft().copyWith(
        meetingPoint: const DraftMeetingPoint(address: 'Gate'),
      );
      expect(
        EventDraftRules.changesScheduleOrPlace(
          before,
          before.copyWith(
            meetingPoint: const DraftMeetingPoint(
              address: 'Gate',
              note: 'by the sign',
            ),
          ),
        ),
        isFalse,
      );
    });
  });
}
