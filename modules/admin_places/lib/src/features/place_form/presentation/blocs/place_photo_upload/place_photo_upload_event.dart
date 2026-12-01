part of 'place_photo_upload_bloc.dart';

sealed class PlacePhotoUploadEvent extends Equatable {
  const PlacePhotoUploadEvent();

  @override
  List<Object?> get props => const [];
}

/// Open the file dialog and upload what is chosen.
final class PlacePhotoChooseRequestedEvent extends PlacePhotoUploadEvent {
  const PlacePhotoChooseRequestedEvent({required this.photoCount});

  /// How many photos the place has.
  final int photoCount;

  @override
  List<Object?> get props => [photoCount];
}

/// Upload a file dropped on the photo area.
final class PlacePhotoFileDroppedEvent extends PlacePhotoUploadEvent {
  const PlacePhotoFileDroppedEvent({
    required this.file,
    required this.photoCount,
  });

  final PlacePhotoFile file;
  final int photoCount;

  @override
  List<Object?> get props => [file, photoCount];
}

/// Upload the file that failed again.
final class PlacePhotoRetriedEvent extends PlacePhotoUploadEvent {
  const PlacePhotoRetriedEvent({required this.photoCount});

  final int photoCount;

  @override
  List<Object?> get props => [photoCount];
}

/// Forget the last result: the area is empty again.
final class PlacePhotoDismissedEvent extends PlacePhotoUploadEvent {
  const PlacePhotoDismissedEvent();
}
