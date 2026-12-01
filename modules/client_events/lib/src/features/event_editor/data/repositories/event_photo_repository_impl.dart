import 'package:client_events/src/features/event_editor/data/api/event_media/kezin_event_media_api.dart';
import 'package:client_events/src/features/event_editor/data/datasources/event_photo_remote_data_source.dart';
import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_refusal.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_photo_refused_failure.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_photo_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: EventPhotoRepository)
class EventPhotoRepositoryImpl implements EventPhotoRepository {
  EventPhotoRepositoryImpl(this._remote);

  final EventPhotoRemoteDataSource _remote;

  @override
  FutureEither<DraftPhoto> upload(AppPickedFile file) async {
    final contentType = file.contentType;
    if (contentType == null) {
      return Left(_refused(PhotoRefusal.unsupportedFormat));
    }
    try {
      final reserved = await _remote.createUpload(
        contentType: contentType,
        sizeBytes: file.bytes.length,
      );
      await _remote.putBytes(
        url: reserved.uploadUrl,
        headers: reserved.uploadHeaders,
        bytes: file.bytes,
      );
      final media = await _remote.completeUpload(reserved.mediaId);
      final image = media.image;
      if (media.status == MediaStatus.rejected || image == null) {
        return Left(_refused(_reason(media.rejectionReason)));
      }
      return Right(DraftPhoto(mediaId: media.mediaId, url: image.url));
    } on Object catch (error) {
      if (error is Exception) {
        final failure = await error.toFailure(source: '$runtimeType.upload');
        final code = failure.details?.errorCode;
        return Left(switch (code) {
          'MEDIA_TOO_LARGE' => _refused(PhotoRefusal.tooLarge),
          'MEDIA_UNSUPPORTED_FORMAT' => _refused(
            PhotoRefusal.unsupportedFormat,
          ),
          'MEDIA_UNREADABLE' => _refused(PhotoRefusal.unreadable),
          _ => failure,
        });
      }
      return Left(InvalidResponseFailure(source: '$runtimeType.upload'));
    }
  }

  EventPhotoRefusedFailure _refused(PhotoRefusal reason) =>
      EventPhotoRefusedFailure(reason: reason, source: '$runtimeType.upload');

  PhotoRefusal _reason(MediaObjectResponseRejectionReason? reason) =>
      switch (reason) {
        MediaObjectResponseRejectionReason.tooLarge => PhotoRefusal.tooLarge,
        MediaObjectResponseRejectionReason.unsupportedFormat =>
          PhotoRefusal.unsupportedFormat,
        _ => PhotoRefusal.unreadable,
      };
}
