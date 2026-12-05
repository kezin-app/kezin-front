import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_details.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_draft_repository.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_place_repository.dart';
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

class _MockPlaces extends Mock implements EventPlaceRepository {}

void main() {
  late _MockDrafts drafts;
  late _MockCatalogs catalogs;
  late _MockPlaces places;

  setUpAll(() => registerFallbackValue(const EventDraft()));

  setUp(() {
    drafts = _MockDrafts();
    catalogs = _MockCatalogs();
    places = _MockPlaces();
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

      final start = (await OpenEventEditorUseCase(drafts, catalogs, places)(
        params,
      )).getOrElse(() => const EventEditorStart());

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

      final start = (await OpenEventEditorUseCase(drafts, catalogs, places)(
        params,
      )).getOrElse(() => const EventEditorStart());

      expect(start.draft, validDraft());
      expect(start.categories, isEmpty);
      expect(start.categoriesFailed, isTrue);
    });

    test('a place of "Create an event here" becomes the location', () async {
      when(() => drafts.read('u-1')).thenAnswer((_) async => const Right(null));
      when(() => catalogs.categories(languageCode: 'en')).thenAnswer(
        (_) async => const Right([]),
      );
      when(() => places.getPlace('p-1')).thenAnswer(
        (_) async => const Right(
          PlaceDetails(
            summary: PlaceSummary(
              id: 'p-1',
              name: 'Kok-Zhailau',
              isNature: true,
              addressText: 'Almaty, Kok-Zhailau',
              latitude: 43.1,
              longitude: 77.1,
            ),
          ),
        ),
      );

      final start = (await OpenEventEditorUseCase(drafts, catalogs, places)(
        const OpenEventEditorParams(
          ownerId: 'u-1',
          languageCode: 'en',
          placeId: 'p-1',
        ),
      )).getOrElse(() => const EventEditorStart());

      expect(
        start.placeLocation,
        const DraftLocation(
          address: 'Almaty, Kok-Zhailau',
          placeId: 'p-1',
          placeName: 'Kok-Zhailau',
          latitude: 43.1,
          longitude: 77.1,
        ),
      );
    });

    test('a place that cannot be read leaves the form empty', () async {
      when(() => drafts.read('u-1')).thenAnswer((_) async => const Right(null));
      when(() => catalogs.categories(languageCode: 'en')).thenAnswer(
        (_) async => const Right([]),
      );
      when(() => places.getPlace('p-1')).thenAnswer(
        (_) async => const Left(UnknownFailure(source: 'test')),
      );

      final start = (await OpenEventEditorUseCase(drafts, catalogs, places)(
        const OpenEventEditorParams(
          ownerId: 'u-1',
          languageCode: 'en',
          placeId: 'p-1',
        ),
      )).getOrElse(() => const EventEditorStart());

      expect(start.placeLocation, isNull);
    });

    test('an unreadable Draft is none', () async {
      when(() => drafts.read('u-1')).thenAnswer(
        (_) async => const Left(UnknownFailure(source: 'test')),
      );
      when(() => catalogs.categories(languageCode: 'en')).thenAnswer(
        (_) async => const Right([]),
      );

      final start = (await OpenEventEditorUseCase(drafts, catalogs, places)(
        params,
      )).getOrElse(() => EventEditorStart(draft: validDraft()));

      expect(start.draft, isNull);
    });
  });

  group('UpdateEventDraftUseCase', () {
    test('keeps an invalid Draft as typed (A2)', () async {
      const draft = EventDraft(title: 'abc');

      final result = await UpdateEventDraftUseCase(drafts)(
        const UpdateEventDraftParams(ownerId: 'u-1', draft: draft),
      );

      final saved = result.getOrElse(() => const EventDraft());
      expect(saved.copyWith(clientDraftId: null), draft);
      expect(saved.clientDraftId, isNotNull);
      verify(() => drafts.write('u-1', saved)).called(1);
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

    test('assigns the idempotency key once and keeps it', () async {
      final first = (await UpdateEventDraftUseCase(drafts)(
        UpdateEventDraftParams(ownerId: 'u-1', draft: validDraft()),
      )).getOrElse(() => const EventDraft());

      expect(first.clientDraftId, isNotNull);

      final second = (await UpdateEventDraftUseCase(drafts)(
        UpdateEventDraftParams(
          ownerId: 'u-1',
          draft: first.copyWith(title: 'Another title'),
        ),
      )).getOrElse(() => const EventDraft());

      expect(second.clientDraftId, first.clientDraftId);
    });

    test('a failing store does not fail the edit', () async {
      when(() => drafts.write(any(), any())).thenAnswer(
        (_) async => const Left(UnknownFailure(source: 'store')),
      );

      final result = await UpdateEventDraftUseCase(drafts)(
        UpdateEventDraftParams(ownerId: 'u-1', draft: validDraft()),
      );

      expect(
        result
            .getOrElse(() => const EventDraft())
            .copyWith(clientDraftId: null),
        validDraft(),
      );
    });
  });

  test('DiscardEventDraftUseCase clears the Draft of the user', () async {
    final result = await DiscardEventDraftUseCase(drafts)('u-1');

    expect(result, const Right<Failure, Unit>(unit));
    verify(() => drafts.clear('u-1')).called(1);
  });
}
