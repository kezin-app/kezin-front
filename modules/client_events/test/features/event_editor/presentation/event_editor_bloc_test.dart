import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_refusal.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_photo_refused_failure.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/discard_event_draft_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/open_event_editor_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/pick_event_photos_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/update_event_draft_use_case.dart';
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

  setUpAll(() {
    registerFallbackValue(
      const OpenEventEditorParams(ownerId: 'x', languageCode: 'en'),
    );
    registerFallbackValue(_file);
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
    when(() => update(any())).thenAnswer(
      (invocation) async => Right(
        (invocation.positionalArguments.first as UpdateEventDraftParams).draft,
      ),
    );
    when(() => discard(any())).thenAnswer((_) async => const Right(unit));
  });

  EventEditorBloc build() {
    final bloc = EventEditorBloc('u-1', open, update, discard, pick, upload);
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
                DraftPhoto(mediaId: 'm-$i', url: 'u-$i', altText: 'a'),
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
}
