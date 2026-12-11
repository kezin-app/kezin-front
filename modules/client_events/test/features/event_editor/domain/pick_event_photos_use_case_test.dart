import 'package:client_events/src/features/event_editor/domain/entities/photo_source.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_photo_access_denied_failure.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_photo_picker.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/photo_access_prompt_repository.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/pick_event_photos_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockPicker extends Mock implements EventPhotoPicker {}

class _MockPrompts extends Mock implements PhotoAccessPromptRepository {}

AppPickedFile _file(String name) => AppPickedFile(
  bytes: const [1, 2, 3],
  filename: name,
  sourcePath: '/$name',
  contentType: 'image/jpeg',
);

void main() {
  late _MockPicker picker;
  late _MockPrompts prompts;
  late PickEventPhotosUseCase useCase;

  setUpAll(() => registerFallbackValue(PhotoSource.gallery));

  setUp(() {
    picker = _MockPicker();
    prompts = _MockPrompts();
    useCase = PickEventPhotosUseCase(picker, prompts);
    when(
      () => prompts.wasShown(any()),
    ).thenAnswer((_) async => const Right(true));
    when(
      () => prompts.markShown(any()),
    ).thenAnswer((_) async => const Right(unit));
  });

  Future<PhotoPick> pick(
    PhotoSource source, {
    int taken = 0,
    bool explained = false,
  }) async => (await useCase(
    PickEventPhotosParams(source: source, taken: taken, explained: explained),
  )).getOrElse(() => throw StateError('failed'));

  group('free places (BRQ-04 R7)', () {
    test('the picker is asked for the places still free', () async {
      when(
        () => picker.pick(PhotoSource.gallery, 3),
      ).thenAnswer((_) async => Right([_file('a'), _file('b')]));

      final result = await pick(PhotoSource.gallery, taken: 2);

      expect(result.files.map((file) => file.filename), ['a', 'b']);
      expect(result.needsExplanation, isFalse);
      verify(() => picker.pick(PhotoSource.gallery, 3)).called(1);
    });

    test('a picker that gives more than the free places is cut', () async {
      when(() => picker.pick(PhotoSource.gallery, 1)).thenAnswer(
        (_) async => Right([_file('a'), _file('b'), _file('c')]),
      );

      final result = await pick(PhotoSource.gallery, taken: 4);

      expect(result.files.map((file) => file.filename), ['a']);
    });

    test('with five places taken the picker is not opened', () async {
      final result = await pick(PhotoSource.gallery, taken: 5);

      expect(result.files, isEmpty);
      expect(result.needsExplanation, isFalse);
      verifyNever(() => picker.pick(any(), any()));
      verifyNever(() => prompts.wasShown(any()));
    });

    test('more than five taken is no place either', () async {
      final result = await pick(PhotoSource.camera, taken: 7);

      expect(result.files, isEmpty);
      verifyNever(() => picker.pick(any(), any()));
    });

    test('a closed picker is an empty answer', () async {
      when(
        () => picker.pick(PhotoSource.camera, 5),
      ).thenAnswer((_) async => const Right([]));

      final result = await pick(PhotoSource.camera);

      expect(result.files, isEmpty);
      expect(result.needsExplanation, isFalse);
    });
  });

  group('the explanation of the access (BRQ-04 A26)', () {
    test('the first use of a source asks for the explanation first', () async {
      when(
        () => prompts.wasShown(PhotoSource.camera),
      ).thenAnswer((_) async => const Right(false));

      final result = await pick(PhotoSource.camera);

      expect(result.needsExplanation, isTrue);
      expect(result.files, isEmpty);
      verifyNever(() => picker.pick(any(), any()));
      verifyNever(() => prompts.markShown(any()));
    });

    test(
      'the explanation of one source does not count for the other',
      () async {
        when(
          () => prompts.wasShown(PhotoSource.camera),
        ).thenAnswer((_) async => const Right(false));
        when(
          () => picker.pick(PhotoSource.gallery, 5),
        ).thenAnswer((_) async => Right([_file('a')]));

        final result = await pick(PhotoSource.gallery);

        expect(result.needsExplanation, isFalse);
        expect(result.files, hasLength(1));
      },
    );

    test('an explained access is marked shown and the picker opens', () async {
      when(
        () => prompts.wasShown(PhotoSource.camera),
      ).thenAnswer((_) async => const Right(false));
      when(
        () => picker.pick(PhotoSource.camera, 5),
      ).thenAnswer((_) async => Right([_file('a')]));

      final result = await pick(PhotoSource.camera, explained: true);

      expect(result.files, hasLength(1));
      verify(() => prompts.markShown(PhotoSource.camera)).called(1);
      verify(() => picker.pick(PhotoSource.camera, 5)).called(1);
    });

    test('a source that was explained before is not asked again', () async {
      when(
        () => picker.pick(PhotoSource.gallery, 5),
      ).thenAnswer((_) async => const Right([]));

      await pick(PhotoSource.gallery);

      verifyNever(() => prompts.markShown(any()));
    });

    test('a store that cannot be read counts as explained', () async {
      when(
        () => prompts.wasShown(any()),
      ).thenAnswer((_) async => const Left(UnknownFailure(source: 'store')));
      when(
        () => picker.pick(PhotoSource.gallery, 5),
      ).thenAnswer((_) async => Right([_file('a')]));

      final result = await pick(PhotoSource.gallery);

      expect(result.needsExplanation, isFalse);
      expect(result.files, hasLength(1));
    });

    test('a store that cannot be written does not stop the picker', () async {
      when(
        () => prompts.markShown(any()),
      ).thenAnswer((_) async => const Left(UnknownFailure(source: 'store')));
      when(
        () => picker.pick(PhotoSource.camera, 5),
      ).thenAnswer((_) async => Right([_file('a')]));

      final result = await pick(PhotoSource.camera, explained: true);

      expect(result.files, hasLength(1));
    });
  });

  group('failures of the device', () {
    test('a refused permission passes through', () async {
      const denied = EventPhotoAccessDeniedFailure(
        photoSource: PhotoSource.camera,
        source: 'picker',
      );
      when(
        () => picker.pick(PhotoSource.camera, 5),
      ).thenAnswer((_) async => const Left(denied));

      final result = await useCase(
        const PickEventPhotosParams(source: PhotoSource.camera, taken: 0),
      );

      expect(result, const Left<Failure, PhotoPick>(denied));
    });
  });
}
