import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_draft_repository.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/discard_event_draft_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/open_event_editor_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/update_event_draft_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../support/event_editor_fixtures.dart';

class _MockDrafts extends Mock implements EventDraftRepository {}

class _MockCatalogs extends Mock implements CatalogRepository {}

void main() {
  late _MockDrafts drafts;
  late _MockCatalogs catalogs;

  setUpAll(() => registerFallbackValue(const EventDraft()));

  setUp(() {
    drafts = _MockDrafts();
    catalogs = _MockCatalogs();
    when(() => drafts.write(any(), any()))
        .thenAnswer((_) async => const Right(unit));
    when(() => drafts.clear(any())).thenAnswer((_) async => const Right(unit));
  });

  group('OpenEventEditorUseCase', () {
    const params = OpenEventEditorParams(ownerId: 'u-1', languageCode: 'en');
    const category = CatalogCategory(
      id: 'c-1',
      slug: 'hiking',
      name: 'Hiking',
      position: 0,
    );

    test('returns the kept Draft and the categories', () async {
      when(() => drafts.read('u-1'))
          .thenAnswer((_) async => Right(validDraft()));
      when(() => catalogs.categories(languageCode: 'en')).thenAnswer(
        (_) async => const Right([category]),
      );

      final start = (await OpenEventEditorUseCase(drafts, catalogs)(params))
          .getOrElse(() => const EventEditorStart());

      expect(start.draft, validDraft());
      expect(start.categories, [category]);
      expect(start.categoriesFailed, isFalse);
    });

    test('a catalog failure keeps the Draft and flags the failure', () async {
      when(() => drafts.read('u-1'))
          .thenAnswer((_) async => Right(validDraft()));
      when(() => catalogs.categories(languageCode: 'en')).thenAnswer(
        (_) async => const Left(UnknownFailure(source: 'test')),
      );

      final start = (await OpenEventEditorUseCase(drafts, catalogs)(params))
          .getOrElse(() => const EventEditorStart());

      expect(start.draft, validDraft());
      expect(start.categories, isEmpty);
      expect(start.categoriesFailed, isTrue);
    });

    test('an unreadable Draft is none', () async {
      when(() => drafts.read('u-1')).thenAnswer(
        (_) async => const Left(UnknownFailure(source: 'test')),
      );
      when(() => catalogs.categories(languageCode: 'en')).thenAnswer(
        (_) async => const Right([]),
      );

      final start = (await OpenEventEditorUseCase(drafts, catalogs)(params))
          .getOrElse(() => EventEditorStart(draft: validDraft()));

      expect(start.draft, isNull);
    });
  });

  group('UpdateEventDraftUseCase', () {
    test('keeps an invalid Draft as typed (A2)', () async {
      const draft = EventDraft(title: 'abc');

      final result = await UpdateEventDraftUseCase(drafts)(
        const UpdateEventDraftParams(ownerId: 'u-1', draft: draft),
      );

      expect(result, const Right<Failure, EventDraft>(draft));
      verify(() => drafts.write('u-1', draft)).called(1);
    });

    test('applies rule A5 before keeping', () async {
      final result = await UpdateEventDraftUseCase(drafts)(
        UpdateEventDraftParams(
          ownerId: 'u-1',
          draft: validDraft().copyWith(capacity: 2),
        ),
      );

      final saved = result.getOrElse(() => const EventDraft());
      expect(saved.joinPolicy, DraftJoinPolicy.approval);
      verify(() => drafts.write('u-1', saved)).called(1);
    });

    test('a Draft with nothing in it is not kept', () async {
      await UpdateEventDraftUseCase(drafts)(
        const UpdateEventDraftParams(ownerId: 'u-1', draft: EventDraft()),
      );

      verify(() => drafts.clear('u-1')).called(1);
      verifyNever(() => drafts.write(any(), any()));
    });

    test('a failing store does not fail the edit', () async {
      when(() => drafts.write(any(), any())).thenThrow(StateError('boom'));

      final result = await UpdateEventDraftUseCase(drafts)(
        UpdateEventDraftParams(ownerId: 'u-1', draft: validDraft()),
      );

      expect(result, Right<Failure, EventDraft>(validDraft()));
    });
  });

  test('DiscardEventDraftUseCase clears the Draft of the user', () async {
    final result = await DiscardEventDraftUseCase(drafts)('u-1');

    expect(result, const Right<Failure, Unit>(unit));
    verify(() => drafts.clear('u-1')).called(1);
  });
}
