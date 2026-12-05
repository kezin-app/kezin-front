import 'package:admin_places/src/features/place_form/domain/entities/place_photo_file.dart';
import 'package:core/core.dart';

/// What happens over the photo drop area.
sealed class PlacePhotoDropEvent {
  const PlacePhotoDropEvent();
}

/// A file is dragged over the area.
final class PlacePhotoDragEnteredEvent extends PlacePhotoDropEvent {
  const PlacePhotoDragEnteredEvent();
}

/// The dragged file left the area without being dropped.
final class PlacePhotoDragLeftEvent extends PlacePhotoDropEvent {
  const PlacePhotoDragLeftEvent();
}

/// A file was dropped on the area.
final class PlacePhotoDroppedEvent extends PlacePhotoDropEvent {
  const PlacePhotoDroppedEvent(this.file);

  final PlacePhotoFile file;
}

/// Where file drops over the photo area come from. The browser delivers a
/// dragged file through the DOM, which Flutter does not pass to its own drag
/// targets, so the platform side provides this stream. It never errors: a
/// platform error is a `Left`.
abstract interface class PlacePhotoDropSource {
  StreamEither<PlacePhotoDropEvent> get events;
}
