import 'package:admin_places/src/features/place_form/domain/entities/place_photo_file.dart';
import 'package:core/core.dart';

/// Opens the browser's file dialog for a place photo; null when the staff
/// member closes it without choosing a file. A browser error is a failure.
abstract interface class PlacePhotoPicker {
  FutureEither<PlacePhotoFile?> pick();
}
