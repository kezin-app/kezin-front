import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_refusal.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_photo_refused_failure.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_photo_picker.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_photo_repository.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/pick_event_photos_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/upload_event_photo_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements EventPhotoRepository {}

class _MockPicker extends Mock implements EventPhotoPicker {}

AppPickedFile _file({String? type = 'image/jpeg', int size = 3}) =>
    AppPickedFile(
      bytes: List.filled(size, 1),
      filename: 'a',
      sourcePath: '/a',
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

  test('a repository that throws is a failed photo', () async {
    when(() => repository.upload(any())).thenThrow(StateError('boom'));

    expect(
      _refusal(await UploadEventPhotoUseCase(repository)(_file())),
      PhotoRefusal.failed,
    );
  });

  test('the picker is not opened without free places', () async {
    final picker = _MockPicker();

    final result = await PickEventPhotosUseCase(picker)(0);

    expect(result, const Right<Failure, List<AppPickedFile>>([]));
    verifyNever(() => picker.pick(any()));
  });

  test('the picker is asked for the free places', () async {
    final picker = _MockPicker();
    when(() => picker.pick(2)).thenAnswer((_) async => Right([_file()]));

    final result = await PickEventPhotosUseCase(picker)(2);

    expect(result.getOrElse(() => []).length, 1);
  });
}
