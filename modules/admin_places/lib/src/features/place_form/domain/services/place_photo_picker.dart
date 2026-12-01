import 'package:admin_places/src/features/place_form/domain/entities/place_photo_file.dart';

/// Opens the browser's file dialog for a place photo; null when the staff
/// member closes it without choosing a file.
abstract interface class PlacePhotoPicker {
  Future<PlacePhotoFile?> pick();
}
