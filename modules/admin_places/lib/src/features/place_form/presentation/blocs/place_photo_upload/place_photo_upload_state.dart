part of 'place_photo_upload_bloc.dart';

final class PlacePhotoUploadState extends Equatable {
  const PlacePhotoUploadState({
    this.status = const StateStatus.initial(),
    this.filename,
    this.file,
    this.uploaded,
  });

  final StateStatus status;

  /// The name of the file being uploaded or that failed.
  final String? filename;

  /// The file that failed, kept for a retry.
  final PlacePhotoFile? file;

  /// The photo the last upload produced.
  final PlacePhoto? uploaded;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, filename, file, uploaded];
}
