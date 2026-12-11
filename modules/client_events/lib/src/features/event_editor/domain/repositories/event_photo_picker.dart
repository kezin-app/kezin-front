import 'package:client_events/src/features/event_editor/domain/entities/photo_source.dart';
import 'package:core/core.dart';

/// The device camera and photo picker (BRQ-04 S1.2).
abstract interface class EventPhotoPicker {
  /// The chosen images, up to [limit]: several from the gallery, one from
  /// the camera; empty when the Organizer closed the picker. A refused
  /// permission is an `EventPhotoAccessDeniedFailure`.
  FutureEither<List<AppPickedFile>> pick(PhotoSource source, int limit);
}
