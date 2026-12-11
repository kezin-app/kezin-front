import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_refusal.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_photo_refused_failure.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_photo_repository.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/upload_event_photo_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements EventPhotoRepository {}

AppPickedFile _file({String? type = 'image/jpeg', int size = 3}) =>
    AppPickedFile(
      bytes: List.filled(size, 1),
      filename: 'summit.jpg',
      sourcePath: '/summit.jpg',
      contentType: type,
    );

PhotoRefusal? _refusal(Either<Failure, DraftPhoto> result) => result.fold(
  (failure) => failure is EventPhotoRefusedFailure ? failure.reason : null,
  (_) => null,
);

void main() {
  late _MockRepository repository;

  setUpAll(() => registerFallbackValue(_file()));

  setUp(() {
    repository = _MockRepository();
    when(() => repository.upload(any())).thenAnswer(
      (_) async => const Right(DraftPhoto(mediaId: 'm', url: 'u')),
    );
  });

  test('JPEG, PNG and HEIC up to 10 MB are uploaded', () async {
    for (final type in ['image/jpeg', 'image/png', 'image/heic']) {
      expect(
        (await UploadEventPhotoUseCase(repository)(_file(type: type)))
            .isRight(),
        isTrue,
      );
    }
    expect(
      (await UploadEventPhotoUseCase(repository)(
        _file(size: 10 * 1024 * 1024),
      )).isRight(),
      isTrue,
    );
  });

  test('over 10 MB is refused before any request', () async {
    final result = await UploadEventPhotoUseCase(repository)(
      _file(size: 10 * 1024 * 1024 + 1),
    );

    expect(_refusal(result), PhotoRefusal.tooLarge);
    verifyNever(() => repository.upload(any()));
  });

  test('another format or an unknown one is refused', () async {
    expect(
      _refusal(
        await UploadEventPhotoUseCase(repository)(_file(type: 'image/gif')),
      ),
      PhotoRefusal.unsupportedFormat,
    );
    expect(
      _refusal(await UploadEventPhotoUseCase(repository)(_file(type: null))),
      PhotoRefusal.unsupportedFormat,
    );
  });

  test('the photo keeps the name and size of its file (A17)', () async {
    final result = await UploadEventPhotoUseCase(repository)(
      _file(size: 1234),
    );

    expect(
      result.getOrElse(() => throw StateError('failed')),
      const DraftPhoto(
        mediaId: 'm',
        url: 'u',
        filename: 'summit.jpg',
        sizeBytes: 1234,
      ),
    );
  });

  test(
    'a file of exactly 10 MB is accepted, one byte more is not (R7)',
    () async {
      final useCase = UploadEventPhotoUseCase(repository);

      expect(
        (await useCase(_file(size: EventDraftRules.photoMaxBytes))).isRight(),
        isTrue,
      );
      expect(
        _refusal(await useCase(_file(size: EventDraftRules.photoMaxBytes + 1))),
        PhotoRefusal.tooLarge,
      );
    },
  );

  test('the format is checked before the size (R7)', () async {
    final result = await UploadEventPhotoUseCase(repository)(
      _file(type: 'image/gif', size: EventDraftRules.photoMaxBytes + 1),
    );

    expect(_refusal(result), PhotoRefusal.unsupportedFormat);
  });

  test('the file is handed to the repository as picked', () async {
    final file = _file();

    await UploadEventPhotoUseCase(repository)(file);

    verify(() => repository.upload(file)).called(1);
  });

  test('a refusal of the server passes through', () async {
    const refused = EventPhotoRefusedFailure(
      reason: PhotoRefusal.unreadable,
      source: 'repository',
    );
    when(
      () => repository.upload(any()),
    ).thenAnswer((_) async => const Left(refused));

    final result = await UploadEventPhotoUseCase(repository)(_file());

    expect(result, const Left<Failure, DraftPhoto>(refused));
  });
}
