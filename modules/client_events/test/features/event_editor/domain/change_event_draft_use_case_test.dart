import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_change.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_draft_repository.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/change_event_draft_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/event_editor_fixtures.dart';

class _MockDrafts extends Mock implements EventDraftRepository {}

void main() {
  late _MockDrafts drafts;
  late ChangeEventDraftUseCase useCase;

  setUpAll(() => registerFallbackValue(const EventDraft()));

  setUp(() {
    drafts = _MockDrafts();
    useCase = ChangeEventDraftUseCase(drafts);
    when(
      () => drafts.write(any(), any()),
    ).thenAnswer((_) async => const Right(unit));
    when(() => drafts.clear(any())).thenAnswer((_) async => const Right(unit));
  });

  Future<EventDraftChange> change(
    EventDraft draft, {
    EventDraft? original,
    int joinedCount = 0,
  }) async => (await useCase(
    ChangeEventDraftParams(
      ownerId: 'u-1',
      draft: draft,
      original: original,
      joinedCount: joinedCount,
      now: testNow,
    ),
  )).getOrElse(() => throw StateError('failed'));

  group('a new event (BRQ-04 S1.3, R12, A2)', () {
    test(
      'keeps an invalid Draft as typed, with its key and save time',
      () async {
        const typed = EventDraft(title: 'abc');

        final result = await change(typed);

        expect(result.draft.title, 'abc');
        expect(result.draft.clientDraftId, isNotNull);
        expect(result.draft.savedAt, testNow);
        verify(() => drafts.write('u-1', result.draft)).called(1);
      },
    );

    test('says what the rules make of it', () async {
      final result = await change(validDraft().copyWith(title: 'abc'));

      expect(
        result.review.issues,
        {EventDraftField.title: EventDraftIssue.tooShort},
      );
      expect(result.review.emptyRequired, 0);
    });

    test('applies rule A5 before keeping it (A5)', () async {
      final result = await change(validDraft().copyWith(capacity: 2));

      expect(result.draft.joinPolicy, DraftJoinPolicy.approval);
      expect(result.draft.joinPolicyAdjusted, isTrue);
      expect(result.review.needsModeratorReview, isTrue);
      verify(() => drafts.write('u-1', result.draft)).called(1);
    });

    test('assigns the idempotency key once and keeps it', () async {
      final first = await change(validDraft());

      final second = await change(first.draft.copyWith(title: 'Another title'));

      expect(second.draft.clientDraftId, first.draft.clientDraftId);
    });

    test('keeps a key the Draft already has', () async {
      final result = await change(validDraft().copyWith(clientDraftId: 'k-1'));

      expect(result.draft.clientDraftId, 'k-1');
    });

    test('the save time is the clock of the call', () async {
      final result = await change(
        validDraft().copyWith(savedAt: DateTime.utc(2020)),
      );

      expect(result.draft.savedAt, testNow);
    });

    test('a Draft with nothing in it is cleared, not kept', () async {
      final result = await change(
        const EventDraft(languages: {DraftLanguage.ru}),
      );

      expect(result.draft.isBlank, isTrue);
      expect(result.draft.clientDraftId, isNull);
      expect(result.draft.savedAt, isNull);
      verify(() => drafts.clear('u-1')).called(1);
      verifyNever(() => drafts.write(any(), any()));
    });

    test('emptying the last field clears the kept Draft', () async {
      final result = await change(
        const EventDraft(
          title: '  ',
          clientDraftId: 'k-1',
          languages: {DraftLanguage.en},
        ),
      );

      expect(result.draft.isBlank, isTrue);
      verify(() => drafts.clear('u-1')).called(1);
    });

    test('a failing write does not fail the change', () async {
      when(
        () => drafts.write(any(), any()),
      ).thenAnswer((_) async => const Left(UnknownFailure(source: 'store')));

      final result = await change(validDraft());

      expect(result.draft.title, validDraft().title);
    });

    test('a failing clear does not fail the change', () async {
      when(
        () => drafts.clear(any()),
      ).thenAnswer((_) async => const Left(UnknownFailure(source: 'store')));

      final result = await change(const EventDraft());

      expect(result.draft.isBlank, isTrue);
    });
  });

  group('an edited event (BRQ-04 S2, A9)', () {
    test('is never kept on the device', () async {
      final original = validDraft();

      final result = await change(
        original.copyWith(title: 'A new title'),
        original: original,
      );

      expect(result.draft.title, 'A new title');
      expect(result.draft.clientDraftId, isNull);
      expect(result.draft.savedAt, isNull);
      verifyNever(() => drafts.write(any(), any()));
      verifyNever(() => drafts.clear(any()));
    });

    test('a blank edited event is not cleared either', () async {
      await change(const EventDraft(), original: validDraft());

      verifyNever(() => drafts.clear(any()));
    });

    test('applies rule A5', () async {
      final original = validDraft();

      final result = await change(
        original.copyWith(capacity: 2),
        original: original,
      );

      expect(result.draft.joinPolicy, DraftJoinPolicy.approval);
    });

    test('the capacity floor of the joined is checked (A9)', () async {
      final original = validDraft();

      final result = await change(
        original.copyWith(capacity: 4),
        original: original,
        joinedCount: 6,
      );

      expect(result.review.issues, {
        EventDraftField.capacity: EventDraftIssue.capacityBelowJoined,
      });
      expect(result.review.joinedCount, 6);
    });

    test('a restriction cannot be added after people joined (A9)', () async {
      final original = validDraft();

      final result = await change(original, original: original, joinedCount: 2);

      expect(result.review.restrictionLocked, isTrue);
    });
  });
}
