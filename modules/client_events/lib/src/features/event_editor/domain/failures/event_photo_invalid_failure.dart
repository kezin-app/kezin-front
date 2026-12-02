import 'package:core/core.dart';

/// `EVENT_PHOTO_INVALID` (422): the server cannot use an attached photo.
final class EventPhotoInvalidFailure extends Failure {
  const EventPhotoInvalidFailure({required super.source, super.details});
}
