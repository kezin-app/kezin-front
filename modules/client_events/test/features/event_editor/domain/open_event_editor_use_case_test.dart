import 'package:client_events/src/common/event_view/domain/entities/event_organizer_info.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_edit_snapshot.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_editor_start.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_details.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_author_repository.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_draft_repository.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_edit_repository.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_place_repository.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/open_event_editor_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../support/event_editor_fixtures.dart';

class _MockDrafts extends Mock implements EventDraftRepository {}

class _MockCatalogs extends Mock implements CatalogRepository {}

class _MockPlaces extends Mock implements EventPlaceRepository {}

class _MockEdits extends Mock implements EventEditRepository {}

class _MockAuthors extends Mock implements EventAuthorRepository {}

const _category = CatalogCategory(
  id: 'c-1',
  slug: 'hiking',
  name: 'Hiking',
  position: 0,
);

const _author = EventOrganizerInfo(
  userId: 'u-1',
  name: 'Aigerim',
  isCommercial: false,
  eventsCreated: 4,
  eventsAttended: 9,
  attendanceRatePercent: 95,
);

const _failure = UnknownFailure(source: 'test');

void main() {
  late _MockDrafts drafts;
  late _MockCatalogs catalogs;
  late _MockPlaces places;
  late _MockEdits edits;
  late _MockAuthors authors;
  late OpenEventEditorUseCase useCase;

  setUpAll(() => registerFallbackValue(const EventDraft()));

  setUp(() {
    drafts = _MockDrafts();
    catalogs = _MockCatalogs();
    places = _MockPlaces();
    edits = _MockEdits();
    authors = _MockAuthors();
    useCase = OpenEventEditorUseCase(drafts, catalogs, places, edits, authors);
    when(
      () => drafts.write(any(), any()),
    ).thenAnswer((_) async => const Right(unit));
    when(() => drafts.read('u-1')).thenAnswer((_) async => const Right(null));
    when(
      () => catalogs.categories(languageCode: any(named: 'languageCode')),
    ).thenAnswer((_) async => const Right([_category]));
    when(() => authors.read('u-1'))
        .thenAnswer((_) async => const Right(_author));
  });

  Future<EventEditorStart> open(OpenEventEditorParams params) async =>
      (await useCase(params)).getOrElse(() => throw StateError('failed'));

  OpenEventEditorParams params({
    String languageCode = 'ru',
    String? placeId,
    String? editEventId,
    String? duplicateOf,
  }) => OpenEventEditorParams(
    ownerId: 'u-1',
    languageCode: languageCode,
    placeId: placeId,
    editEventId: editEventId,
    duplicateOf: duplicateOf,
    now: testNow,
  );

  group('a new event (BRQ-04 S1, R17, R21, AC22, AC23, AC27)', () {
    test('starts with the app language, no type and nothing else', () async {
      final start = await open(params(languageCode: 'kk'));

      expect(start.draft.languages, {DraftLanguage.kk});
      expect(start.draft.visibility, isNull);
      expect(start.draft.isBlank, isTrue);
      expect(start.keptDraft, isNull);
      expect(start.review.emptyRequired, 7);
      expect(start.categories, [_category]);
      expect(start.author, _author);
      expect(start.cityId, isNull);
      expect(start.joinedCount, 0);
      verifyNever(() => drafts.write(any(), any()));
    });

    test('an unknown app language prefills no language', () async {
      final start = await open(params(languageCode: 'de'));

      expect(start.draft.languages, isEmpty);
      expect(start.review.emptyRequired, 8);
    });

    test('the categories come in the app language', () async {
      await open(params(languageCode: 'en'));

      verify(() => catalogs.categories(languageCode: 'en')).called(1);
    });

    test('a Draft kept on the device is offered, not applied', () async {
      when(
        () => drafts.read('u-1'),
      ).thenAnswer((_) async => Right(validDraft()));

      final start = await open(params());

      expect(start.keptDraft, validDraft());
      expect(start.draft, isNot(validDraft()));
      expect(start.draft.isBlank, isTrue);
    });

    test('an unreadable kept Draft is none', () async {
      when(
        () => drafts.read('u-1'),
      ).thenAnswer((_) async => const Left(_failure));

      final start = await open(params());

      expect(start.keptDraft, isNull);
    });

    test('"Create an event here" prefills the place', () async {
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

      final start = await open(params(placeId: 'p-1'));

      expect(
        start.draft.location,
        const DraftLocation(
          address: 'Almaty, Kok-Zhailau',
          placeId: 'p-1',
          placeName: 'Kok-Zhailau',
          latitude: 43.1,
          longitude: 77.1,
        ),
      );
      expect(start.review.emptyRequired, 6);
    });

    test('a place that cannot be read leaves the location empty', () async {
      when(
        () => places.getPlace('p-1'),
      ).thenAnswer((_) async => const Left(_failure));

      final start = await open(params(placeId: 'p-1'));

      expect(start.draft.location, isNull);
    });
  });

  group('the catalog and the Organizer row are optional', () {
    test(
      'a categories failure is flagged and the editor still opens',
      () async {
        when(
          () => catalogs.categories(languageCode: any(named: 'languageCode')),
        ).thenAnswer((_) async => const Left(_failure));
        when(
          () => drafts.read('u-1'),
        ).thenAnswer((_) async => Right(validDraft()));

        final start = await open(params());

        expect(start.categories, isEmpty);
        expect(start.categoriesFailed, isTrue);
        expect(start.offline, isFalse);
        expect(start.keptDraft, validDraft());
      },
    );

    test('no connection means offline (A21, AC28)', () async {
      when(
        () => catalogs.categories(languageCode: any(named: 'languageCode')),
      ).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );

      final start = await open(params());

      expect(start.categoriesFailed, isTrue);
      expect(start.offline, isTrue);
    });

    test('an author that cannot be read leaves the row out', () async {
      when(
        () => authors.read('u-1'),
      ).thenAnswer((_) async => const Left(_failure));

      final start = await open(params());

      expect(start.author, isNull);
      expect(start.categories, [_category]);
    });

    test('a loaded catalog is not flagged', () async {
      final start = await open(params());

      expect(start.categoriesFailed, isFalse);
      expect(start.offline, isFalse);
    });
  });

  group('editing a published event (BRQ-04 S2, A9)', () {
    final published = validDraft().copyWith(
      clientDraftId: null,
      photosAltText: 'Summit',
    );

    setUp(() {
      when(() => edits.load('e-1')).thenAnswer(
        (_) async => Right(
          EventEditSnapshot(draft: published, cityId: 'city-1', joinedCount: 3),
        ),
      );
    });

    test('returns the values, the city and the joined count', () async {
      final start = await open(params(editEventId: 'e-1'));

      expect(start.draft, published);
      expect(start.cityId, 'city-1');
      expect(start.joinedCount, 3);
      expect(start.review.joinedCount, 3);
      expect(start.review.restrictionLocked, isTrue);
      expect(start.keptDraft, isNull);
      expect(start.categories, [_category]);
      expect(start.author, _author);
    });

    test('measures the rules against the clock of the call', () async {
      final afterStart = DateTime.utc(2026, 12, 5, 9);

      final start = (await useCase(
        OpenEventEditorParams(
          ownerId: 'u-1',
          languageCode: 'ru',
          editEventId: 'e-1',
          now: afterStart,
        ),
      )).getOrElse(() => throw StateError('failed'));

      expect(start.review.issues, isNotEmpty);
    });

    test('never touches the Draft on the device', () async {
      await open(params(editEventId: 'e-1'));

      verifyNever(() => drafts.read(any()));
      verifyNever(() => drafts.write(any(), any()));
      verifyNever(() => drafts.clear(any()));
    });

    test('an event that cannot be loaded is a failure', () async {
      when(
        () => edits.load('e-1'),
      ).thenAnswer((_) async => const Left(_failure));

      final result = await useCase(params(editEventId: 'e-1'));

      expect(result, const Left<Failure, EventEditorStart>(_failure));
      verifyNever(
        () => catalogs.categories(languageCode: any(named: 'languageCode')),
      );
    });

    test('a categories failure still opens the event', () async {
      when(
        () => catalogs.categories(languageCode: any(named: 'languageCode')),
      ).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );

      final start = await open(params(editEventId: 'e-1'));

      expect(start.draft, published);
      expect(start.offline, isTrue);
      expect(start.categoriesFailed, isTrue);
    });

    test('an author failure leaves the row out', () async {
      when(
        () => authors.read('u-1'),
      ).thenAnswer((_) async => const Left(_failure));

      final start = await open(params(editEventId: 'e-1'));

      expect(start.author, isNull);
      expect(start.draft, published);
    });
  });

  group('duplicating an own event (BRQ-04 S6, AC14)', () {
    final original = validDraft().copyWith(
      clientDraftId: 'old-key',
      photosAltText: 'Summit',
      costOutside: const DraftCostOutside(amountKzt: 1500, covers: 'Entry'),
    );

    setUp(() {
      when(() => edits.load('e-1')).thenAnswer(
        (_) async => Right(
          EventEditSnapshot(draft: original, cityId: 'city-1', joinedCount: 5),
        ),
      );
    });

    test('clears the dates and starts a new idempotency key', () async {
      final start = await open(params(duplicateOf: 'e-1'));

      expect(start.draft.startAt, isNull);
      expect(start.draft.endAt, isNull);
      expect(start.draft.clientDraftId, isNotNull);
      expect(start.draft.clientDraftId, isNot('old-key'));
      expect(start.draft.savedAt, testNow);
    });

    test('keeps the rest of the event', () async {
      final start = await open(params(duplicateOf: 'e-1'));

      expect(start.draft.title, original.title);
      expect(start.draft.categoryId, original.categoryId);
      expect(start.draft.location, original.location);
      expect(start.draft.capacity, original.capacity);
      expect(start.draft.languages, original.languages);
      expect(start.draft.costOutside, original.costOutside);
      expect(start.draft.photosAltText, 'Summit');
    });

    test('is a new event: no city, no joined count, no kept Draft', () async {
      final start = await open(params(duplicateOf: 'e-1'));

      expect(start.cityId, isNull);
      expect(start.joinedCount, 0);
      expect(start.review.joinedCount, 0);
      expect(start.review.restrictionLocked, isFalse);
      expect(start.keptDraft, isNull);
      // The empty dates count as still to fill (R20).
      expect(start.review.emptyRequired, 1);
    });

    test('is written to the draft repository, replacing the old one', () async {
      final start = await open(params(duplicateOf: 'e-1'));

      verify(() => drafts.write('u-1', start.draft)).called(1);
      verifyNever(() => drafts.read(any()));
    });

    test('applies the join policy rule A5 to the copy', () async {
      when(() => edits.load('e-1')).thenAnswer(
        (_) async => Right(
          EventEditSnapshot(
            draft: original.copyWith(capacity: 2),
            cityId: 'city-1',
          ),
        ),
      );

      final start = await open(params(duplicateOf: 'e-1'));

      expect(start.draft.joinPolicy, DraftJoinPolicy.approval);
      expect(start.draft.joinPolicyAdjusted, isTrue);
    });

    test('each copy has its own key', () async {
      final first = await open(params(duplicateOf: 'e-1'));
      final second = await open(params(duplicateOf: 'e-1'));

      expect(first.draft.clientDraftId, isNot(second.draft.clientDraftId));
    });

    test(
      'an event that cannot be loaded is a failure, nothing written',
      () async {
        when(
          () => edits.load('e-1'),
        ).thenAnswer((_) async => const Left(_failure));

        final result = await useCase(params(duplicateOf: 'e-1'));

        expect(result, const Left<Failure, EventEditorStart>(_failure));
        verifyNever(() => drafts.write(any(), any()));
      },
    );

    test('a failing write does not fail the copy', () async {
      when(
        () => drafts.write(any(), any()),
      ).thenAnswer((_) async => const Left(_failure));

      final start = await open(params(duplicateOf: 'e-1'));

      expect(start.draft.startAt, isNull);
    });

    test('an author failure leaves the row out', () async {
      when(
        () => authors.read('u-1'),
      ).thenAnswer((_) async => const Left(_failure));

      final start = await open(params(duplicateOf: 'e-1'));

      expect(start.author, isNull);
    });
  });
}
