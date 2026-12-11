import 'package:client_events/src/features/event_editor/data/repositories/local_photo_access_prompt_repository.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_source.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockStorage extends Mock implements LocalStorage {}

void main() {
  late _MockStorage storage;
  late LocalPhotoAccessPromptRepository repository;

  setUp(() {
    storage = _MockStorage();
    repository = LocalPhotoAccessPromptRepository(storage);
  });

  test('one key per source', () {
    expect(
      LocalPhotoAccessPromptRepository.keyOf(PhotoSource.camera),
      'event_photo_access_explained_camera',
    );
    expect(
      LocalPhotoAccessPromptRepository.keyOf(PhotoSource.gallery),
      'event_photo_access_explained_gallery',
    );
  });

  group('wasShown (BRQ-04 A26)', () {
    test('a source with a key was explained', () async {
      when(
        () => storage.containsKey(key: 'event_photo_access_explained_camera'),
      ).thenAnswer((_) async => true);

      final result = await repository.wasShown(PhotoSource.camera);

      expect(result.getOrElse(() => false), isTrue);
    });

    test(
      'a source without a key was not, and the other is independent',
      () async {
        when(
          () => storage.containsKey(key: 'event_photo_access_explained_camera'),
        ).thenAnswer((_) async => true);
        when(
          () =>
              storage.containsKey(key: 'event_photo_access_explained_gallery'),
        ).thenAnswer((_) async => false);

        final result = await repository.wasShown(PhotoSource.gallery);

        expect(result.getOrElse(() => true), isFalse);
      },
    );

    test('a storage that cannot be read answers shown', () async {
      when(
        () => storage.containsKey(key: any(named: 'key')),
      ).thenThrow(StateError('keychain locked'));

      final result = await repository.wasShown(PhotoSource.camera);

      expect(result.getOrElse(() => false), isTrue);
    });
  });

  group('markShown', () {
    test('writes the key of the source', () async {
      when(
        () => storage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenAnswer((_) async {});

      final result = await repository.markShown(PhotoSource.gallery);

      expect(result.isRight(), isTrue);
      verify(
        () => storage.write(
          key: 'event_photo_access_explained_gallery',
          value: '1',
        ),
      ).called(1);
    });

    test(
      'a storage that cannot be written is a failure, not a throw',
      () async {
        when(
          () => storage.write(
            key: any(named: 'key'),
            value: any(named: 'value'),
          ),
        ).thenThrow(StateError('disk full'));

        final result = await repository.markShown(PhotoSource.camera);

        expect(result.isLeft(), isTrue);
      },
    );
  });
}
