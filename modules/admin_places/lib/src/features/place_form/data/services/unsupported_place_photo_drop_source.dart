import 'package:admin_places/src/features/place_form/domain/services/place_photo_drop_source.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// No file drops yet: the browser delivers a dragged file through the DOM,
/// and no platform hook is wired for it (the workspace has no `package:web`
/// dependency in this module). The photo area still works by choosing a file;
/// a platform source replaces this one when the hook is approved (see the
/// decisions log).
@LazySingleton(as: PlacePhotoDropSource)
class UnsupportedPlacePhotoDropSource implements PlacePhotoDropSource {
  const UnsupportedPlacePhotoDropSource();

  @override
  StreamEither<PlacePhotoDropEvent> get events => const Stream.empty();
}
