import 'dart:async';

import 'package:client_events/src/common/event_view/domain/entities/event_organizer_info.dart';
import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_change.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_review.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_editor_block.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_editor_start.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_save_check.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_update_result.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_refusal.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_source.dart';
import 'package:client_events/src/features/event_editor/domain/entities/publish_result.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_content_prohibited_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_draft_invalid_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_photo_access_denied_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_photo_refused_failure.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/change_event_draft_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/check_event_editor_connection_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/check_event_save_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/list_event_categories_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/open_event_editor_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/pick_event_photos_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/publish_event_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/restart_event_draft_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/update_event_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/upload_event_photo_use_case.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockOpen extends Mock implements OpenEventEditorUseCase {}

class _MockChange extends Mock implements ChangeEventDraftUseCase {}

class _MockRestart extends Mock implements RestartEventDraftUseCase {}

class _MockPick extends Mock implements PickEventPhotosUseCase {}

class _MockUpload extends Mock implements UploadEventPhotoUseCase {}

class _MockPublish extends Mock implements PublishEventUseCase {}

class _MockCheckSave extends Mock implements CheckEventSaveUseCase {}

class _MockUpdate extends Mock implements UpdateEventUseCase {}

class _MockConnection extends Mock
    implements CheckEventEditorConnectionUseCase {}

class _MockCategories extends Mock implements ListEventCategoriesUseCase {}

const _file = AppPickedFile(
  bytes: [1, 2, 3],
  filename: 'walk.jpg',
  sourcePath: '/tmp/walk.jpg',
  contentType: 'image/jpeg',
);

const _fresh = EventDraft(languages: {DraftLanguage.ru});
const _kept = EventDraft(title: 'Kept hike', languages: {DraftLanguage.ru});
const List<CatalogCategory> _categories = [
  CatalogCategory(id: 'cat-1', slug: 'hikes', name: 'Hikes', position: 1),
];
const _author = EventOrganizerInfo(
  userId: 'u-1',
  name: 'Bakha E.',
  isCommercial: false,
  eventsCreated: 24,
  eventsAttended: 12,
);

void main() {
  late _MockOpen open;
  late _MockChange change;
  late _MockRestart restart;
  late _MockPick pick;
  late _MockUpload upload;
  late _MockPublish publish;
  late _MockCheckSave checkSave;
  late _MockUpdate update;
  late _MockConnection connection;
  late _MockCategories listCategories;

  setUpAll(() {
    registerFallbackValue(
      const OpenEventEditorParams(ownerId: 'u', languageCode: 'ru'),
    );
    registerFallbackValue(
      const ChangeEventDraftParams(ownerId: 'u', draft: EventDraft()),
    );
    registerFallbackValue(
      const RestartEventDraftParams(ownerId: 'u', languageCode: 'ru'),
    );
    registerFallbackValue(
      const PickEventPhotosParams(source: PhotoSource.gallery, taken: 0),
    );
    registerFallbackValue(_file);
    registerFallbackValue(
      const PublishEventParams(
        ownerId: 'u',
        draft: EventDraft(),
        languageCode: 'ru',
      ),
    );
    registerFallbackValue(
      const CheckEventSaveParams(
        draft: EventDraft(),
        original: EventDraft(),
        joinedCount: 0,
      ),
    );
    registerFallbackValue(
      const UpdateEventParams(eventId: 'e', draft: EventDraft(), cityId: null),
    );
  });

  setUp(() {
    open = _MockOpen();
    change = _MockChange();
    restart = _MockRestart();
    pick = _MockPick();
    upload = _MockUpload();
    publish = _MockPublish();
    checkSave = _MockCheckSave();
    update = _MockUpdate();
    connection = _MockConnection();
    listCategories = _MockCategories();
    // A change answers the Draft it was given, reviewed as "3 left".
    when(() => change(any())).thenAnswer((invocation) async {
      final params =
          invocation.positionalArguments.single as ChangeEventDraftParams;
      return Right(
        EventDraftChange(
          draft: params.draft,
          review: EventDraftReview(
            emptyRequired: 3,
            joinedCount: params.joinedCount,
          ),
        ),
      );
    });
  });

  EventEditorBloc build({String? editEventId}) {
    final bloc = EventEditorBloc(
      'user-1',
      editEventId,
      open,
      change,
      restart,
      pick,
      upload,
      publish,
      checkSave,
      update,
      connection,
      listCategories,
    );
    addTearDown(bloc.close);
    return bloc;
  }

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 20));

  void answerOpen(EventEditorStart start) =>
      when(() => open(any())).thenAnswer((_) async => Right(start));

  const started = EventEditorEvent.started(languageCode: 'ru');

  Future<EventEditorBloc> opened({
    EventEditorStart? start,
    String? editEventId,
  }) async {
    answerOpen(
      start ??
          const EventEditorStart(
            draft: _fresh,
            review: EventDraftReview(emptyRequired: 7),
            categories: _categories,
            author: _author,
          ),
    );
    final bloc = build(editEventId: editEventId)..add(started);
    await settle();
    return bloc;
  }

  group('opening (S1, S2, S6)', () {
    test('a new event opens the editor with its defaults (R17, R21)', () async {
      final bloc = await opened();

      expect(bloc.state.phase, EventEditorPhase.editing);
      expect(bloc.state.draft, _fresh);
      expect(bloc.state.review.emptyRequired, 7);
      expect(bloc.state.categories, _categories);
      expect(bloc.state.author, _author);
      expect(bloc.state.isEdit, isFalse);
      expect(
        verify(() => open(captureAny())).captured.single,
        const OpenEventEditorParams(ownerId: 'user-1', languageCode: 'ru'),
      );
    });

    test('a new language names the categories again and keeps the Draft '
        '(BRQ-14 AC2)', () async {
      const russian = [
        CatalogCategory(
          id: 'cat-1',
          slug: 'hikes',
          name: 'Походы',
          position: 1,
        ),
      ];
      when(() => listCategories('ru'))
          .thenAnswer((_) async => const Right(russian));
      final bloc = await opened();

      bloc.add(const EventEditorEvent.languageChanged(languageCode: 'ru'));
      await settle();
      expect(bloc.state.categories, russian);
      expect(bloc.state.draft, _fresh);

      when(() => listCategories('kk')).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );
      bloc.add(const EventEditorEvent.languageChanged(languageCode: 'kk'));
      await settle();
      expect(bloc.state.categories, russian);
    });

    test('a kept Draft is offered first (AC22)', () async {
      final bloc = await opened(
        start: const EventEditorStart(
          draft: _fresh,
          review: EventDraftReview(emptyRequired: 7),
          keptDraft: _kept,
        ),
      );

      expect(bloc.state.phase, EventEditorPhase.draftOffer);
      expect(bloc.state.keptDraft, _kept);
      expect(bloc.state.draft, _fresh);
    });

    test('"Continue draft" opens the kept Draft as restored (A18)', () async {
      final bloc = await opened(
        start: const EventEditorStart(
          draft: _fresh,
          review: EventDraftReview(emptyRequired: 7),
          keptDraft: _kept,
        ),
      );
      bloc.add(const EventEditorEvent.continued());
      await settle();

      expect(bloc.state.phase, EventEditorPhase.editing);
      expect(bloc.state.draft, _kept);
      expect(bloc.state.keptDraft, isNull);
      expect(bloc.state.draftRestored, isTrue);
      expect(bloc.state.review.emptyRequired, 3);
    });

    test('"New event" deletes the kept Draft and starts empty', () async {
      when(() => restart(any())).thenAnswer(
        (_) async => const Right(
          EventDraftChange(
            draft: _fresh,
            review: EventDraftReview(emptyRequired: 7),
          ),
        ),
      );
      final bloc = await opened(
        start: const EventEditorStart(
          draft: _fresh,
          review: EventDraftReview(emptyRequired: 7),
          keptDraft: _kept,
        ),
      );
      bloc.add(const EventEditorEvent.restarted(languageCode: 'ru'));
      await settle();

      expect(bloc.state.phase, EventEditorPhase.editing);
      expect(bloc.state.draft, _fresh);
      expect(bloc.state.keptDraft, isNull);
      expect(bloc.state.draftRestored, isFalse);
      expect(
        verify(() => restart(captureAny())).captured.single,
        const RestartEventDraftParams(ownerId: 'user-1', languageCode: 'ru'),
      );
    });

    test('an event to edit opens with its values as the original', () async {
      const draft = EventDraft(
        title: 'Hike',
        visibility: DraftVisibility.public,
      );
      final bloc = await opened(
        editEventId: 'event-1',
        start: const EventEditorStart(
          draft: draft,
          review: EventDraftReview(joinedCount: 8),
          cityId: 'city-1',
          joinedCount: 8,
        ),
      );

      expect(bloc.state.isEdit, isTrue);
      expect(bloc.state.original, draft);
      expect(bloc.state.editCityId, 'city-1');
      expect(bloc.state.review.joinedCount, 8);
      expect(
        verify(() => open(captureAny())).captured.single,
        const OpenEventEditorParams(
          ownerId: 'user-1',
          languageCode: 'ru',
          editEventId: 'event-1',
        ),
      );
    });

    test('a copy opens as a duplicated Draft (S6)', () async {
      answerOpen(
        const EventEditorStart(
          draft: _kept,
          review: EventDraftReview(emptyRequired: 1),
        ),
      );
      final bloc = build()
        ..add(
          const EventEditorEvent.started(
            languageCode: 'ru',
            duplicateOf: 'event-9',
          ),
        );
      await settle();

      expect(bloc.state.duplicated, isTrue);
      expect(bloc.state.isEdit, isFalse);
      expect(bloc.state.review.emptyRequired, 1);
    });

    test('an event that cannot be read fails, and a retry says so', () async {
      const failure = UnknownFailure(source: 'test');
      when(() => open(any())).thenAnswer((_) async => const Left(failure));
      final bloc = build(editEventId: 'event-1')..add(started);
      await settle();

      expect(bloc.state.phase, EventEditorPhase.failed);
      expect(bloc.state.loadFailure, failure);

      final gate = Completer<void>();
      when(() => open(any())).thenAnswer((_) async {
        await gate.future;
        return const Left(failure);
      });
      bloc.add(started);
      await settle();
      expect(bloc.state.retrying, isTrue);
      gate.complete();
      await settle();
      expect(bloc.state.retrying, isFalse);
    });

    test('no network at opening shows the editor offline (A21)', () async {
      final bloc = await opened(
        start: const EventEditorStart(
          draft: _fresh,
          review: EventDraftReview(emptyRequired: 7),
          categoriesFailed: true,
          offline: true,
        ),
      );

      expect(bloc.state.offline, isTrue);
      expect(bloc.state.categoriesFailed, isTrue);
    });
  });

  group('sheets change the Draft', () {
    test('«Название и тип»: the type, title and category go through the '
        'use case and are kept', () async {
      final bloc = await opened();
      const changed = EventDraft(
        visibility: DraftVisibility.private,
        title: 'Hike',
        categoryId: 'cat-1',
        languages: {DraftLanguage.ru},
      );
      bloc.add(const EventEditorEvent.changed(changed));
      await settle();

      expect(bloc.state.draft, changed);
      expect(bloc.state.review.emptyRequired, 3);
      expect(
        verify(() => change(captureAny())).captured.single,
        const ChangeEventDraftParams(ownerId: 'user-1', draft: changed),
      );
    });

    test("«Когда»: the instants of the sheet replace the Draft's", () async {
      final bloc = await opened();
      final start = DateTime.utc(2026, 12, 14, 5);
      final draft = _fresh.copyWith(
        startAt: start,
        endAt: start.add(const Duration(hours: 2)),
      );
      bloc.add(EventEditorEvent.changed(draft));
      await settle();

      expect(bloc.state.draft.startAt, start);
      expect(bloc.state.draft.endAt, start.add(const Duration(hours: 2)));
    });

    test('«Кто может присоединиться»: the use case may answer another '
        'Draft (A5) and it wins', () async {
      const asked = EventDraft(
        visibility: DraftVisibility.public,
        capacity: 2,
      );
      final adjusted = asked.copyWith(
        joinPolicy: DraftJoinPolicy.approval,
        joinPolicyAdjusted: true,
      );
      when(() => change(any())).thenAnswer(
        (_) async => Right(
          EventDraftChange(
            draft: adjusted,
            review: const EventDraftReview(needsModeratorReview: true),
          ),
        ),
      );
      final bloc = await opened();
      bloc.add(const EventEditorEvent.changed(asked));
      await settle();

      expect(bloc.state.draft, adjusted);
      expect(bloc.state.review.needsModeratorReview, isTrue);
    });

    test('«О встрече»: a changed text clears the P19 notice (S5.2)', () async {
      when(() => publish(any())).thenAnswer(
        (_) async => const Left(EventContentProhibitedFailure(source: 'test')),
      );
      final bloc = await opened();
      bloc.add(const EventEditorEvent.publishRequested(languageCode: 'ru'));
      await settle();
      expect(bloc.state.contentProhibited, isTrue);
      expect(bloc.state.hasIssue(EventEditorBlock.about), isTrue);

      bloc.add(
        EventEditorEvent.changed(_fresh.copyWith(capacity: 4)),
      );
      await settle();
      expect(bloc.state.contentProhibited, isTrue);

      bloc.add(
        EventEditorEvent.changed(
          _fresh.copyWith(description: 'A calm walk for everyone.'),
        ),
      );
      await settle();
      expect(bloc.state.contentProhibited, isFalse);
    });

    test('«Где» and «Дополнительно»: an edit passes the original and the '
        'joined count, and is never kept as a Draft (A9)', () async {
      const original = EventDraft(title: 'Hike', capacity: 10);
      final bloc = await opened(
        editEventId: 'event-1',
        start: const EventEditorStart(
          draft: original,
          review: EventDraftReview(joinedCount: 8),
          joinedCount: 8,
        ),
      );
      final changed = original.copyWith(capacity: 6);
      bloc.add(EventEditorEvent.changed(changed));
      await settle();

      expect(
        verify(() => change(captureAny())).captured.single,
        ChangeEventDraftParams(
          ownerId: 'user-1',
          draft: changed,
          original: original,
          joinedCount: 8,
        ),
      );
    });

    test('the latest change wins', () async {
      final bloc = await opened();
      bloc
        ..add(EventEditorEvent.changed(_fresh.copyWith(title: 'A')))
        ..add(EventEditorEvent.changed(_fresh.copyWith(title: 'AB')));
      await settle();

      expect(bloc.state.draft.title, 'AB');
    });
  });

  group('errors of a block (A2)', () {
    const review = EventDraftReview(
      issues: {
        EventDraftField.visibility: EventDraftIssue.required,
        EventDraftField.title: EventDraftIssue.tooShort,
        EventDraftField.startAt: EventDraftIssue.required,
      },
      emptyRequired: 2,
    );

    test('an empty value is quiet, an invalid one shows at once', () async {
      final bloc = await opened(
        start: const EventEditorStart(draft: _fresh, review: review),
      );

      expect(bloc.state.issueOf(EventDraftField.visibility), isNull);
      expect(
        bloc.state.issueOf(EventDraftField.title),
        EventDraftIssue.tooShort,
      );
      expect(bloc.state.blocksInError, [EventEditorBlock.header]);
      expect(bloc.state.shownIssueCount, 1);
    });

    test('«Готово» shows the empty values of that block only', () async {
      final bloc = await opened(
        start: const EventEditorStart(draft: _fresh, review: review),
      );
      bloc.add(const EventEditorEvent.blockChecked(EventEditorBlock.header));
      await settle();

      expect(
        bloc.state.issueOf(EventDraftField.visibility),
        EventDraftIssue.required,
      );
      expect(bloc.state.issueOf(EventDraftField.startAt), isNull);
      expect(bloc.state.shownIssueCount, 2);
    });

    test('Publish shows every error and keeps the Draft', () async {
      when(() => publish(any())).thenAnswer(
        (_) async => Left(
          EventDraftInvalidFailure(issues: review.issues, source: 'test'),
        ),
      );
      final bloc = await opened(
        start: const EventEditorStart(draft: _fresh, review: review),
      );
      bloc.add(const EventEditorEvent.publishRequested(languageCode: 'ru'));
      await settle();

      expect(bloc.state.showAllIssues, isTrue);
      expect(bloc.state.publishStatus, isA<ErrorStateStatus>());
      expect(bloc.state.blocksInError, [
        EventEditorBlock.header,
        EventEditorBlock.when,
      ]);
      expect(bloc.state.shownIssueCount, 3);
      expect(bloc.state.draft, _fresh);
    });
  });

  test('the start and end time are one error on the page (R20)', () async {
    final bloc = await opened(
      start: const EventEditorStart(
        draft: _fresh,
        review: EventDraftReview(
          issues: {
            EventDraftField.startAt: EventDraftIssue.required,
            EventDraftField.endAt: EventDraftIssue.required,
            EventDraftField.category: EventDraftIssue.required,
          },
          emptyRequired: 2,
        ),
      ),
    );
    bloc
      ..add(const EventEditorEvent.blockChecked(EventEditorBlock.when))
      ..add(const EventEditorEvent.blockChecked(EventEditorBlock.header));
    await settle();

    // As many as «Осталось заполнить» counts.
    expect(bloc.state.shownIssueCount, bloc.state.review.emptyRequired);
  });

  group('«Фото»', () {
    test('the first use of a source asks for the explanation', () async {
      when(
        () => pick(any()),
      ).thenAnswer((_) async => const Right(PhotoPick.needsExplanation()));
      final bloc = await opened();
      bloc.add(const EventEditorEvent.photosRequested(PhotoSource.camera));
      await settle();

      expect(bloc.state.photoAccessPrompt, PhotoSource.camera);

      bloc.add(const EventEditorEvent.photoAccessPromptClosed());
      await settle();
      expect(bloc.state.photoAccessPrompt, isNull);
    });

    test('an allowed source picks, uploads and adds the photo', () async {
      const photo = DraftPhoto(mediaId: 'm-1', url: '/m-1.jpg');
      when(
        () => pick(any()),
      ).thenAnswer((_) async => const Right(PhotoPick.files([_file])));
      when(() => upload(any())).thenAnswer((_) async => const Right(photo));
      final bloc = await opened();
      bloc.add(
        const EventEditorEvent.photosRequested(
          PhotoSource.gallery,
          explained: true,
        ),
      );
      await settle();

      expect(bloc.state.uploads, isEmpty);
      expect(bloc.state.draft.photos, [photo]);
      expect(
        verify(() => pick(captureAny())).captured.single,
        const PickEventPhotosParams(
          source: PhotoSource.gallery,
          taken: 0,
          explained: true,
        ),
      );
    });

    test('a photo on its way shows as an upload', () async {
      final gate = Completer<Either<Failure, DraftPhoto>>();
      when(() => upload(any())).thenAnswer((_) => gate.future);
      final bloc = await opened();
      bloc.add(const EventEditorEvent.photoPicked(_file));
      await settle();

      expect(bloc.state.uploads.single.filename, 'walk.jpg');
      expect(bloc.state.uploads.single.refusal, isNull);

      gate.complete(const Right(DraftPhoto(mediaId: 'm-1', url: '/m.jpg')));
      await settle();
      expect(bloc.state.uploads, isEmpty);
    });

    test(
      'a refused photo stays with its reason; the others are kept',
      () async {
        when(() => upload(any())).thenAnswer(
          (_) async => const Left(
            EventPhotoRefusedFailure(
              reason: PhotoRefusal.tooLarge,
              source: 'test',
            ),
          ),
        );
        final bloc = await opened();
        bloc.add(const EventEditorEvent.photoPicked(_file));
        await settle();

        expect(bloc.state.uploads.single.refusal, PhotoRefusal.tooLarge);
        expect(bloc.state.draft.photos, isEmpty);
      },
    );

    test('"Retry" uploads the same file again', () async {
      var calls = 0;
      when(() => upload(any())).thenAnswer((_) async {
        calls++;
        return calls == 1
            ? const Left(UnknownFailure(source: 'test'))
            : const Right(DraftPhoto(mediaId: 'm-1', url: '/m.jpg'));
      });
      final bloc = await opened();
      bloc.add(const EventEditorEvent.photoPicked(_file));
      await settle();
      expect(bloc.state.uploads.single.refusal, PhotoRefusal.failed);

      bloc.add(
        EventEditorEvent.uploadRetried(bloc.state.uploads.single.localId),
      );
      await settle();
      expect(bloc.state.uploads, isEmpty);
      expect(bloc.state.draft.photos.single.mediaId, 'm-1');
    });

    test('a removed upload leaves the list and drops its answer', () async {
      final gate = Completer<Either<Failure, DraftPhoto>>();
      when(() => upload(any())).thenAnswer((_) => gate.future);
      final bloc = await opened();
      bloc.add(const EventEditorEvent.photoPicked(_file));
      await settle();
      bloc.add(
        EventEditorEvent.uploadRemoved(bloc.state.uploads.single.localId),
      );
      await settle();
      expect(bloc.state.uploads, isEmpty);

      gate.complete(const Right(DraftPhoto(mediaId: 'm-1', url: '/m.jpg')));
      await settle();
      expect(bloc.state.draft.photos, isEmpty);
    });

    test('a refused access shows its notice until closed', () async {
      when(() => pick(any())).thenAnswer(
        (_) async => const Left(
          EventPhotoAccessDeniedFailure(
            photoSource: PhotoSource.camera,
            source: 'test',
          ),
        ),
      );
      final bloc = await opened();
      bloc.add(const EventEditorEvent.photosRequested(PhotoSource.camera));
      await settle();
      expect(bloc.state.photoAccessDenied, PhotoSource.camera);

      bloc.add(const EventEditorEvent.photoAccessNoticeClosed());
      await settle();
      expect(bloc.state.photoAccessDenied, isNull);
    });
  });

  group('publishing (S1.4)', () {
    test('the button shows its progress and the result is kept', () async {
      final gate = Completer<Either<Failure, PublishResult>>();
      when(() => publish(any())).thenAnswer((_) => gate.future);
      final bloc = await opened();
      bloc.add(const EventEditorEvent.publishRequested(languageCode: 'ru'));
      await settle();
      expect(bloc.state.publishStatus.isLoading, isTrue);

      // A second tap while one runs is dropped.
      bloc.add(const EventEditorEvent.publishRequested(languageCode: 'ru'));
      gate.complete(
        const Right(PublishResult(eventId: 'event-1', underReview: true)),
      );
      await settle();

      expect(bloc.state.publishStatus, const StateStatus.success());
      expect(bloc.state.published?.eventId, 'event-1');
      verify(() => publish(any())).called(1);
    });

    test('no network holds publishing until the connection answers '
        '(A21)', () async {
      when(() => publish(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );
      final bloc = await opened();
      bloc.add(const EventEditorEvent.publishRequested(languageCode: 'ru'));
      await settle();
      expect(bloc.state.offline, isTrue);

      when(() => connection(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );
      bloc.add(const EventEditorEvent.connectionRetried(languageCode: 'ru'));
      await settle();
      expect(bloc.state.offline, isTrue);
      expect(bloc.state.checkingConnection, isFalse);

      when(
        () => connection(any()),
      ).thenAnswer(
        (_) async => const Right<Failure, List<CatalogCategory>>(_categories),
      );
      bloc.add(const EventEditorEvent.connectionRetried(languageCode: 'ru'));
      await settle();
      expect(bloc.state.offline, isFalse);
      expect(bloc.state.categories, _categories);
      expect(bloc.state.publishStatus, const StateStatus.initial());
    });

    test('a server error keeps the Draft for a retry', () async {
      when(() => publish(any())).thenAnswer(
        (_) async => const Left(UnknownFailure(source: 'test')),
      );
      final bloc = await opened();
      bloc.add(const EventEditorEvent.publishRequested(languageCode: 'ru'));
      await settle();

      expect(bloc.state.publishStatus, isA<ErrorStateStatus>());
      expect(bloc.state.offline, isFalse);
      expect(bloc.state.draft, _fresh);
    });
  });

  group('saving an edit (S2)', () {
    const original = EventDraft(title: 'Hike', capacity: 10);

    Future<EventEditorBloc> editing() => opened(
      editEventId: 'event-1',
      start: const EventEditorStart(
        draft: original,
        review: EventDraftReview(joinedCount: 8),
        cityId: 'city-1',
        joinedCount: 8,
      ),
    );

    test('Save asks what must be confirmed first (R8, A8)', () async {
      const check = EventSaveCheck(
        notifiesParticipants: true,
        withinTwoHours: true,
        joinedCount: 8,
      );
      when(() => checkSave(any())).thenAnswer((_) async => const Right(check));
      final bloc = await editing();
      bloc.add(const EventEditorEvent.saveRequested());
      await settle();

      expect(bloc.state.saveCheck, check);
      expect(bloc.state.showAllIssues, isTrue);
      verifyNever(() => update(any()));

      bloc.add(const EventEditorEvent.saveDismissed());
      await settle();
      expect(bloc.state.saveCheck, isNull);
    });

    test('an invalid edit shows its errors and asks nothing (A9)', () async {
      const issues = {
        EventDraftField.capacity: EventDraftIssue.capacityBelowJoined,
      };
      when(() => checkSave(any())).thenAnswer(
        (_) async => const Left(
          EventDraftInvalidFailure(issues: issues, source: 'test'),
        ),
      );
      final bloc = await editing();
      bloc.add(const EventEditorEvent.saveRequested());
      await settle();

      expect(bloc.state.saveCheck, isNull);
      expect(bloc.state.saveStatus, isA<ErrorStateStatus>());
      expect(
        bloc.state.issueOf(EventDraftField.capacity),
        EventDraftIssue.capacityBelowJoined,
      );
      expect(bloc.state.review.joinedCount, 8);
    });

    test('a confirmed save updates the event', () async {
      const saved = EventUpdateResult(
        hiddenPendingReview: false,
        participantsNotified: true,
      );
      when(() => update(any())).thenAnswer((_) async => const Right(saved));
      final bloc = await editing();
      bloc.add(const EventEditorEvent.saveConfirmed());
      await settle();

      expect(bloc.state.saveStatus, const StateStatus.success());
      expect(bloc.state.saved, saved);
      expect(
        verify(() => update(captureAny())).captured.single,
        const UpdateEventParams(
          eventId: 'event-1',
          draft: original,
          cityId: 'city-1',
          joinedCount: 8,
        ),
      );
    });

    test('a new event has nothing to save', () async {
      final bloc = await opened();
      bloc
        ..add(const EventEditorEvent.saveRequested())
        ..add(const EventEditorEvent.saveConfirmed());
      await settle();

      verifyNever(() => checkSave(any()));
      verifyNever(() => update(any()));
    });
  });
}
