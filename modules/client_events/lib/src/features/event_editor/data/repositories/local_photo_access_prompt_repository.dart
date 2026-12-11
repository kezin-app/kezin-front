import 'package:client_events/src/features/event_editor/domain/entities/photo_source.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/photo_access_prompt_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The explained accesses on the device's [LocalStorage], one key per
/// source. A storage that cannot be read answers "shown": the device asks
/// for the access itself anyway.
@Singleton(as: PhotoAccessPromptRepository)
class LocalPhotoAccessPromptRepository implements PhotoAccessPromptRepository {
  LocalPhotoAccessPromptRepository(this._storage);

  static const keyPrefix = 'event_photo_access_explained_';

  final LocalStorage _storage;

  static String keyOf(PhotoSource source) => '$keyPrefix${source.name}';

  @override
  FutureEither<bool> wasShown(PhotoSource source) async {
    try {
      return Right(await _storage.containsKey(key: keyOf(source)));
    } on Object {
      return const Right(true);
    }
  }

  @override
  FutureEither<Unit> markShown(PhotoSource source) async {
    try {
      await _storage.write(key: keyOf(source), value: '1');
      return const Right(unit);
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.markShown'));
    }
  }
}
