import 'package:client_events/src/features/event_editor/domain/entities/photo_source.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Remembers on the device that the Organizer has read why the editor asks
/// for the camera or the photo library, so it is explained once.
abstract interface class PhotoAccessPromptRepository {
  FutureEither<bool> wasShown(PhotoSource source);

  FutureEither<Unit> markShown(PhotoSource source);
}
