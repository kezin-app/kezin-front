import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_edit_snapshot.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_draft_repository.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_edit_repository.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/duplicate_event_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../support/event_editor_fixtures.dart';

class _MockEdits extends Mock implements EventEditRepository {}

class _MockCatalogs extends Mock implements CatalogRepository {}

class _MockDrafts extends Mock implements EventDraftRepository {}

void main() {
  late _MockEdits edits;
  late _MockCatalogs catalogs;
  late _MockDrafts drafts;
  late DuplicateEventUseCase useCase;

  setUpAll(() => registerFallbackValue(const EventDraft()));

  setUp(() {
    edits = _MockEdits();
    catalogs = _MockCatalogs();
    drafts = _MockDrafts();
    useCase = DuplicateEventUseCase(edits, catalogs, drafts);
    when(
      () => catalogs.categories(languageCode: any(named: 'languageCode')),
    ).thenAnswer((_) async => const Right([]));
    when(() => drafts.write(any(), any())).thenAnswer(
      (_) async => const Right(unit),
    );
  });

  const params = DuplicateEventParams(
    ownerId: 'u-1',
    eventId: 'e-1',
    languageCode: 'en',
  );

  test(
    'copies everything but the dates into a new Draft of the user (AC14)',
    () async {
      when(() => edits.load('e-1')).thenAnswer(
        (_) async => Right(
          EventEditSnapshot(
            draft: validDraft().copyWith(clientDraftId: 'old-key'),
            cityId: 'city-1',
          ),
        ),
      );

      final start = (await useCase(params)).getOrElse(
        () => throw StateError('failed'),
      );

      final copy = start.snapshot.draft;
      expect(copy.startAt, isNull);
      expect(copy.endAt, isNull);
      expect(copy.title, validDraft().title);
      expect(copy.location, validDraft().location);
      expect(copy.capacity, validDraft().capacity);
      expect(copy.clientDraftId, isNotNull);
      expect(copy.clientDraftId, isNot('old-key'));
      verify(() => drafts.write('u-1', copy)).called(1);
    },
  );

  test(
    'an event that cannot be read is a failure and keeps the Draft',
    () async {
      when(() => edits.load('e-1')).thenAnswer(
        (_) async => const Left(UnknownFailure(source: 'test')),
      );

      expect((await useCase(params)).isLeft(), isTrue);
      verifyNever(() => drafts.write(any(), any()));
    },
  );
}
