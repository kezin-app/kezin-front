import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_places/src/features/place_form/data/datasources/place_media_remote_data_source.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_draft.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_photo_file.dart';
import 'package:admin_places/src/features/place_form/domain/repositories/place_photo_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: PlacePhotoRepository)
class PlacePhotoRepositoryImpl implements PlacePhotoRepository {
  PlacePhotoRepositoryImpl(this._remote);

  final PlaceMediaRemoteDataSource _remote;

  /// The upload slots by the media types the server takes.
  static const _contentTypes = {
    'image/jpeg': api.AdminMediaUploadRequestContentType.imageJpeg,
    'image/png': api.AdminMediaUploadRequestContentType.imagePng,
    'image/heic': api.AdminMediaUploadRequestContentType.imageHeic,
  };

  /// The upload being put: the data source needs the whole response.
  final Map<String, api.AdminMediaUploadResponse> _tickets = {};

  @override
  FutureEither<PlaceUploadTicket> reserve({
    required String contentType,
    required int sizeBytes,
  }) async {
    final source = '$runtimeType.reserve';
    final type = _contentTypes[contentType];
    if (type == null) {
      return Left(
        api.AdminApiFailure(
          source: source,
          statusCode: 422,
          errorCode: 'MEDIA_UNSUPPORTED_FORMAT',
          details: const FailureDetails(statusCode: 422),
        ),
      );
    }
    try {
      final response = await _remote.createUpload(
        api.AdminMediaUploadRequest(
          purpose: api.AdminMediaUploadRequestPurpose.placePhoto,
          contentType: type,
          sizeBytes: sizeBytes,
        ),
      );
      _tickets[response.mediaId] = response;
      return Right(
        PlaceUploadTicket(
          mediaId: response.mediaId,
          uploadUrl: response.uploadUrl,
          headers: response.uploadHeaders,
        ),
      );
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<Unit> put(PlaceUploadTicket ticket, List<int> bytes) async {
    final source = '$runtimeType.put';
    final upload = _tickets[ticket.mediaId];
    if (upload == null) {
      return Left(
        api.AdminApiFailure(
          source: source,
          statusCode: 404,
          errorCode: 'MEDIA_NOT_FOUND',
          details: const FailureDetails(statusCode: 404),
        ),
      );
    }
    try {
      await _remote.putFile(upload, bytes);
      return const Right(unit);
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<PlacePhoto> complete(String mediaId) async {
    final source = '$runtimeType.complete';
    try {
      final response = await _remote.completeUpload(mediaId);
      _tickets.remove(mediaId);
      final image = response.image;
      if (response.status != api.AdminMediaObjectResponseStatus.ready ||
          image == null) {
        return Left(
          api.AdminApiFailure(
            source: source,
            statusCode: 422,
            errorCode: switch (response.rejectionReason) {
              api.AdminMediaObjectResponseRejectionReason.tooLarge =>
                'MEDIA_TOO_LARGE',
              api.AdminMediaObjectResponseRejectionReason.unsupportedFormat =>
                'MEDIA_UNSUPPORTED_FORMAT',
              api.AdminMediaObjectResponseRejectionReason.unreadable ||
              null => 'MEDIA_UNREADABLE',
            },
            details: const FailureDetails(statusCode: 422),
          ),
        );
      }
      return Right(PlacePhoto(mediaId: response.mediaId, imageUrl: image.url));
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
