import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:core/core.dart';

/// Uploads one event photo with presigned media (AD-14): reserve, PUT, then
/// the server's content check. A refused photo is an
/// `EventPhotoRefusedFailure`.
abstract interface class EventPhotoRepository {
  FutureEither<DraftPhoto> upload(AppPickedFile file);
}
