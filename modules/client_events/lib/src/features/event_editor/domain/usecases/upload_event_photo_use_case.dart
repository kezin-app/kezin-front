import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_refusal.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_photo_refused_failure.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_photo_repository.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Checks one picked photo against the limits (JPEG / PNG / HEIC, up to
/// 10 MB; BRQ-04 R7) and uploads it. A file over the limit or of another
/// format is refused with its reason before any request (A17). The photo
/// keeps the name and size of its file for the photo row.
@lazySingleton
class UploadEventPhotoUseCase extends UseCase<DraftPhoto, AppPickedFile> {
  UploadEventPhotoUseCase(this._repository);

  static const _formats = {'image/jpeg', 'image/png', 'image/heic'};

  final EventPhotoRepository _repository;

  @override
  FutureEither<DraftPhoto> call(AppPickedFile file) async {
    if (!_formats.contains(file.contentType)) {
      return Left(
        EventPhotoRefusedFailure(
          reason: PhotoRefusal.unsupportedFormat,
          source: '$runtimeType',
        ),
      );
    }
    if (file.bytes.length > EventDraftRules.photoMaxBytes) {
      return Left(
        EventPhotoRefusedFailure(
          reason: PhotoRefusal.tooLarge,
          source: '$runtimeType',
        ),
      );
    }
    final uploaded = await _repository.upload(file);
    return uploaded.map(
      (photo) => DraftPhoto(
        mediaId: photo.mediaId,
        url: photo.url,
        filename: file.filename,
        sizeBytes: file.bytes.length,
      ),
    );
  }
}
