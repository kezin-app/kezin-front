import 'dart:async';

import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_edit_snapshot.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_update_result.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_refusal.dart';
import 'package:client_events/src/features/event_editor/domain/entities/publish_result.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_photo_refused_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/organizing_restricted_failure.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/discard_event_draft_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/duplicate_event_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/load_event_for_edit_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/open_event_editor_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/pick_event_photos_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/publish_event_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/update_event_draft_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/update_event_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/upload_event_photo_use_case.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/event_editor_fixtures.dart';

class _MockOpen extends Mock implements OpenEventEditorUseCase {}

class _MockUpdate extends Mock implements UpdateEventDraftUseCase {}

class _MockDiscard extends Mock implements DiscardEventDraftUseCase {}

class _MockPick extends Mock implements PickEventPhotosUseCase {}

class _MockUpload extends Mock implements UploadEventPhotoUseCase {}

class _MockPublish extends Mock implements PublishEventUseCase {}

class _MockLoadForEdit extends Mock implements LoadEventForEditUseCase {}

class _MockUpdateEvent extends Mock implements UpdateEventUseCase {}

class _MockDuplicate extends Mock implements DuplicateEventUseCase {}

const _file = AppPickedFile(
  bytes: [1, 2, 3],
  filename: 'a.jpg',
  sourcePath: '/a.jpg',
  contentType: 'image/jpeg',
);

void main() {
  late _MockOpen open;
  late _MockUpdate update;
  late _MockDiscard discard;
  late _MockPick pick;
  late _MockUpload upload;
  late _MockPublish publish;
  late _MockLoadForEdit loadForEdit;
  late _MockUpdateEvent updateEvent;
  late _MockDuplicate duplicate;
  String? editEventId;

  setUpAll(() {
    registerFallbackValue(
      const OpenEventEditorParams(ownerId: 'x', languageCode: 'en'),
    );
    registerFallbackValue(_file);
    registerFallbackValue(
      const PublishEventParams(
        ownerId: 'x',
        draft: EventDraft(),
        languageCode: 'en',
      ),
    );
    registerFallbackValue(
      const UpdateEventDraftParams(ownerId: 'x', draft: EventDraft()),
    );
  });

  setUp(() {
    open = _MockOpen();
    update = _MockUpdate();
    discard = _MockDiscard();
    pick = _MockPick();
    upload = _MockUpload();
    publish = _MockPublish();
    loadForEdit = _MockLoadForEdit();
    updateEvent = _MockUpdateEvent();
    duplicate = _MockDuplicate();
    editEventId = null;
    when(() => update(any())).thenAnswer(
      (invocation) async => Right(
        (invocation.positionalArguments.first as UpdateEventDraftParams).draft,
      ),
    );
    when(() => discard(any())).thenAnswer((_) async => const Right(unit));
  });

  EventEditorBloc build() {
    final bloc = EventEditorBloc(
      'u-1',
      editEventId,
      open,
      update,
      discard,
      pick,
      upload,
      publish,
      loadForEdit,
      updateEvent,
      duplicate,
    );
    addTearDown(bloc.close);
    return bloc;
  }

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('without a kept Draft the form opens empty', () async {
    when(() => open(any())).thenAnswer(
      (_) async => const Right(EventEditorStart()),
    );
    final bloc = build()
      ..add(const EventEditorEvent.started(languageCode: 'en'));
    await settle();

    expect(bloc.state.phase, EventEditorPhase.editing);
    expect(bloc.state.draft, const EventDraft());
    verify(
      () => open(
        const OpenEventEditorParams(ownerId: 'u-1', languageCode: 'en'),
      ),
    ).called(1);
  });

  test('a kept Draft offers the choice (AC22); Continue opens it', () async {
    when(() => open(any())).thenAnswer(
      (_) async => Right(EventEditorStart(draft: validDraft())),
    );
    final bloc = build()
      ..add(const EventEditorEvent.started(languageCode: 'ru'));
    await settle();

    expect(bloc.state.phase, EventEditorPhase.choice);

    bloc.add(const EventEditorEvent.continued());
    await settle();

    expect(bloc.state.phase, EventEditorPhase.editing);
    expect(bloc.state.draft, validDraft());
  });

  test('New event discards the kept Draft and opens an empty form', () async {
    when(() => open(any())).thenAnswer(
      (_) async => Right(EventEditorStart(draft: validDraft())),
    );
    final bloc = build()
      ..add(const EventEditorEvent.started(languageCode: 'en'));
    await settle();

    bloc.add(const EventEditorEvent.restarted());
    await settle();

    verify(() => discard('u-1')).called(1);
    expect(bloc.state.phase, EventEditorPhase.editing);
    expect(bloc.state.draft, const EventDraft());
  });

  test(
    'a change is shown, kept for the user and replaced by the normalized Draft',
    () async {
      when(() => open(any())).thenAnswer(
        (_) async => const Right(EventEditorStart()),
      );
      final normalized = validDraft().copyWith(title: 'Normalized title');
      when(() => update(any())).thenAnswer((_) async => Right(normalized));
      final bloc = build()
        ..add(const EventEditorEvent.started(languageCode: 'en'));
      await settle();
      final states = <EventDraft>[];
      bloc.stream.listen((state) => states.add(state.draft));

      bloc.add(EventEditorEvent.changed(validDraft()));
      await settle();

      expect(states, [validDraft(), normalized]);
      verify(
        () =>
            update(UpdateEventDraftParams(ownerId: 'u-1', draft: validDraft())),
      ).called(1);
    },
  );

  test('validation requested shows the empty required fields', () async {
    when(() => open(any())).thenAnswer(
      (_) async => const Right(EventEditorStart()),
    );
    final bloc = build()
      ..add(const EventEditorEvent.started(languageCode: 'en'));
    await settle();

    bloc.add(const EventEditorEvent.validationRequested());
    await settle();

    expect(bloc.state.showAllIssues, isTrue);
  });

  group('photos (Story 105.3)', () {
    const photo = DraftPhoto(mediaId: 'm-1', url: 'https://x/m-1.jpg');

    Future<EventEditorBloc> started() async {
      when(() => open(any())).thenAnswer(
        (_) async => const Right(EventEditorStart()),
      );
      final bloc = build()
        ..add(const EventEditorEvent.started(languageCode: 'en'));
      await settle();
      return bloc;
    }

    test('the picker is asked for the places still free', () async {
      when(() => pick(any())).thenAnswer((_) async => const Right([]));
      final bloc = await started();
      bloc.add(
        EventEditorEvent.changed(
          validDraft().copyWith(
            photos: [
              for (var i = 0; i < 3; i++)
                DraftPhoto(mediaId: 'm-$i', url: 'u-$i'),
            ],
          ),
        ),
      );
      await settle();

      bloc.add(const EventEditorEvent.photosRequested());
      await settle();

      verify(() => pick(2)).called(1);
    });

    test('an accepted photo joins the Draft and is kept', () async {
      when(() => upload(any())).thenAnswer((_) async => const Right(photo));
      final bloc = await started();

      bloc.add(const EventEditorEvent.photoPicked(_file));
      await settle();
      await settle();

      expect(bloc.state.uploads, isEmpty);
      expect(bloc.state.draft.photos, [photo]);
      verify(
        () => update(
          const UpdateEventDraftParams(
            ownerId: 'u-1',
            draft: EventDraft(photos: [photo]),
          ),
        ),
      ).called(1);
    });

    test(
      'a refused photo stays in the list with its reason until dismissed',
      () async {
        when(() => upload(any())).thenAnswer(
          (_) async => const Left(
            EventPhotoRefusedFailure(
              reason: PhotoRefusal.tooLarge,
              source: 'test',
            ),
          ),
        );
        final bloc = await started();

        bloc.add(const EventEditorEvent.photoPicked(_file));
        await settle();

        expect(bloc.state.uploads.single.refusal, PhotoRefusal.tooLarge);
        expect(bloc.state.draft.photos, isEmpty);

        bloc.add(
          EventEditorEvent.uploadDismissed(bloc.state.uploads.single.localId),
        );
        await settle();

        expect(bloc.state.uploads, isEmpty);
      },
    );

    test('another failure is a plain failed upload', () async {
      when(() => upload(any())).thenAnswer(
        (_) async => const Left(UnknownFailure(source: 'test')),
      );
      final bloc = await started();

      bloc.add(const EventEditorEvent.photoPicked(_file));
      await settle();

      expect(bloc.state.uploads.single.refusal, PhotoRefusal.failed);
    });
  });

  group('publish (Story 105.4)', () {
    Future<EventEditorBloc> opened() async {
      when(() => open(any())).thenAnswer(
        (_) async => Right(EventEditorStart(draft: validDraft())),
      );
      final bloc = build()
        ..add(const EventEditorEvent.started(languageCode: 'kk'))
        ..add(const EventEditorEvent.continued());
      await settle();
      return bloc;
    }

    test('publishes the Draft of the user and keeps the result', () async {
      when(() => publish(any())).thenAnswer(
        (_) async => const Right(
          PublishResult(eventId: 'e-1', underReview: true),
        ),
      );
      final bloc = await opened();

      bloc.add(const EventEditorEvent.publishRequested(languageCode: 'kk'));
      await settle();

      expect(bloc.state.publishStatus.isSuccess, isTrue);
      expect(bloc.state.published?.eventId, 'e-1');
      expect(bloc.state.showAllIssues, isTrue);
      verify(
        () => publish(
          PublishEventParams(
            ownerId: 'u-1',
            draft: validDraft(),
            languageCode: 'kk',
          ),
        ),
      ).called(1);
    });

    test('a failure is kept and the Draft stays', () async {
      when(() => publish(any())).thenAnswer(
        (_) async => const Left(
          OrganizingRestrictedFailure(source: 'test', reason: 'Spam'),
        ),
      );
      final bloc = await opened();

      bloc.add(const EventEditorEvent.publishRequested(languageCode: 'en'));
      await settle();

      expect(bloc.state.publishStatus.isError, isTrue);
      expect(bloc.state.published, isNull);
      expect(bloc.state.draft, validDraft());
    });

    test('a second tap while one runs is dropped', () async {
      when(() => publish(any())).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return const Right(PublishResult(eventId: 'e-1', underReview: false));
      });
      final bloc = await opened();

      bloc
        ..add(const EventEditorEvent.publishRequested(languageCode: 'en'))
        ..add(const EventEditorEvent.publishRequested(languageCode: 'en'));
      await Future<void>.delayed(const Duration(milliseconds: 80));

      verify(() => publish(any())).called(1);
    });
  });

  group('editing a published event (Story 105.5)', () {
    final snapshot = EventEditSnapshot(draft: validDraft(), cityId: 'city-1');

    setUpAll(() {
      registerFallbackValue(
        const LoadEventForEditParams(eventId: 'x', languageCode: 'en'),
      );
      registerFallbackValue(
        const UpdateEventParams(
          eventId: 'x',
          draft: EventDraft(),
          cityId: null,
        ),
      );
    });

    Future<EventEditorBloc> opened() async {
      editEventId = 'e-1';
      when(() => loadForEdit(any())).thenAnswer(
        (_) async => Right(EventEditStart(snapshot: snapshot)),
      );
      final bloc = build()
        ..add(const EventEditorEvent.started(languageCode: 'en'));
      await settle();
      return bloc;
    }

    test(
      'opens with the event values and never reads the device Draft',
      () async {
        final bloc = await opened();

        expect(bloc.state.phase, EventEditorPhase.editing);
        expect(bloc.state.draft, validDraft());
        expect(bloc.state.original, validDraft());
        verifyNever(() => open(any()));
      },
    );

    test('a change is not kept on the device', () async {
      final bloc = await opened();

      bloc.add(EventEditorEvent.changed(validDraft().copyWith(capacity: 3)));
      await settle();

      expect(bloc.state.draft.capacity, 3);
      verifyNever(() => update(any()));
    });

    test('a failed load is a failed phase', () async {
      editEventId = 'e-1';
      when(() => loadForEdit(any())).thenAnswer(
        (_) async => const Left(UnknownFailure(source: 'test')),
      );
      final bloc = build()
        ..add(const EventEditorEvent.started(languageCode: 'en'));
      await settle();

      expect(bloc.state.phase, EventEditorPhase.failed);
      expect(bloc.state.loadFailure, isNotNull);
    });

    test(
      'Retry keeps the failed phase with Retry loading until the answer',
      () async {
        editEventId = 'e-1';
        when(() => loadForEdit(any())).thenAnswer(
          (_) async => const Left(UnknownFailure(source: 'test')),
        );
        final bloc = build()
          ..add(const EventEditorEvent.started(languageCode: 'en'));
        await settle();

        final answer = Completer<Either<Failure, EventEditStart>>();
        when(() => loadForEdit(any())).thenAnswer((_) => answer.future);
        bloc.add(const EventEditorEvent.started(languageCode: 'en'));
        await settle();

        expect(bloc.state.phase, EventEditorPhase.failed);
        expect(bloc.state.loadFailure, isNotNull);
        expect(bloc.state.retrying, isTrue);

        answer.complete(Right(EventEditStart(snapshot: snapshot)));
        await settle();

        expect(bloc.state.phase, EventEditorPhase.editing);
        expect(bloc.state.retrying, isFalse);
        expect(bloc.state.loadFailure, isNull);
      },
    );

    test('save sends the edited values with the event city', () async {
      when(() => updateEvent(any())).thenAnswer(
        (_) async => const Right(
          EventUpdateResult(
            hiddenPendingReview: false,
            participantsNotified: true,
          ),
        ),
      );
      final bloc = await opened();

      bloc.add(const EventEditorEvent.saveRequested());
      await settle();

      expect(bloc.state.saveStatus.isSuccess, isTrue);
      verify(
        () => updateEvent(
          UpdateEventParams(
            eventId: 'e-1',
            draft: validDraft(),
            cityId: 'city-1',
          ),
        ),
      ).called(1);
    });
  });
}
