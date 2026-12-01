import 'package:admin_places/src/features/place_form/domain/entities/place_draft.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_photo_file.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

abstract interface class PlacePhotoRepository {
  /// `admin_media_create_upload`: reserves the photo and gets where to put
  /// the file.
  FutureEither<PlaceUploadTicket> reserve({
    required String contentType,
    required int sizeBytes,
  });

  /// PUTs the file to the presigned URL of [ticket].
  FutureEither<Unit> put(PlaceUploadTicket ticket, List<int> bytes);

  /// `admin_media_complete_upload`: the server checks and processes the file.
  FutureEither<PlacePhoto> complete(String mediaId);
}
