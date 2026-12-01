import 'package:client_events/src/features/event_editor/domain/repositories/event_photo_picker.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Opens the device picker for up to `limit` photos (BRQ-04 R7).
@lazySingleton
class PickEventPhotosUseCase extends UseCase<List<AppPickedFile>, int> {
  PickEventPhotosUseCase(this._picker);

  final EventPhotoPicker _picker;

  @override
  FutureEither<List<AppPickedFile>> call(int limit) =>
      limit <= 0 ? Future.value(const Right([])) : _picker.pick(limit);
}
