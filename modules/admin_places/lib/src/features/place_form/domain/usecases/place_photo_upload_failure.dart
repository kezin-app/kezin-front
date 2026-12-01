import 'package:admin_places/src/features/place_form/domain/entities/place_photo_file.dart';
import 'package:core/core.dart';

/// A photo upload failed after the file was known: [cause] says why, and
/// [file] is what was being uploaded, so the same file can be sent again
/// without opening the file dialog (BRQ-13 S6 step 1).
final class PlacePhotoUploadFailure extends Failure {
  const PlacePhotoUploadFailure({
    required super.source,
    required this.cause,
    required this.file,
  }) : super(details: null);

  final Failure cause;
  final PlacePhotoFile file;

  @override
  List<Object?> get props => [...super.props, cause, file];
}
