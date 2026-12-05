import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_places/src/common/domain/analytics/place_events.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_draft.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_form_issue.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_photo_file.dart';
import 'package:admin_places/src/features/place_form/domain/repositories/place_photo_repository.dart';
import 'package:admin_places/src/features/place_form/domain/services/place_photo_picker.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/place_photo_upload_failure.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

class UploadPlacePhotoParams extends Equatable {
  const UploadPlacePhotoParams({required this.photoCount, this.file});

  /// The file to upload; null opens the file dialog first.
  final PlacePhotoFile? file;

  /// How many photos the place already has.
  final int photoCount;

  @override
  List<Object?> get props => [file, photoCount];
}

/// Uploads a photo of a place (BRQ-13 S6 step 1; D-24): opens the file dialog
/// when no file is given, refuses a place that already has 10 photos, a file
/// that is not a JPEG, PNG or HEIC image or is over 10 MB before any request,
/// reserves the upload (`admin_media_create_upload`), PUTs the file to the
/// presigned URL and finishes it (`admin_media_complete_upload`). Completes
/// with null when the file dialog is closed without a file. Support is
/// read-only: with that role (or nobody signed in) it makes no request and
/// fails as forbidden. The alt text is given when the photo is attached to
/// the place, not here.
@lazySingleton
class UploadPlacePhotoUseCase
    extends UseCase<PlacePhoto?, UploadPlacePhotoParams> {
  UploadPlacePhotoUseCase(this._repository, this._picker, this._session);

  final PlacePhotoRepository _repository;
  final PlacePhotoPicker _picker;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<PlacePhoto?> call(UploadPlacePhotoParams params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (staff.role == AdminStaffRole.support) {
      return Left(_failure(source, 403, 'FORBIDDEN'));
    }
    if (params.photoCount >= PlaceFormRules.maxPhotos) {
      return Left(_failure(source, 422, 'PLACE_PHOTO_INVALID'));
    }
    final picked = await _pick(params);
    final notPicked = picked.fold<Failure?>((failure) => failure, (_) => null);
    if (notPicked != null) return Left(notPicked);
    final file = picked.getOrElse(() => null);
    if (file == null) return const Right(null);
    final contentType = PlacePhotoRules.contentTypeOf(file);
    if (contentType == null) {
      return Left(_refused(source, file, 'MEDIA_UNSUPPORTED_FORMAT'));
    }
    if (file.size > PlacePhotoRules.maxBytes) {
      return Left(_refused(source, file, 'MEDIA_TOO_LARGE'));
    }
    if (file.size == 0) {
      return Left(_refused(source, file, 'MEDIA_UNREADABLE'));
    }

    final uploaded = await _upload(file, contentType);
    // The file travels with the failure so the same one can be sent again.
    final result = uploaded.leftMap<Failure>(
      (failure) =>
          PlacePhotoUploadFailure(source: source, cause: failure, file: file),
    );
    unawaited(
      Analytics.track(
        result.fold(
          (failure) => PlaceUseCaseEvent.failure(
            'upload_photo',
            properties: {
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
            },
          ),
          (_) => PlaceUseCaseEvent.success('upload_photo'),
        ),
      ),
    );
    return result;
  }

  Future<Either<Failure, PlacePhoto?>> _upload(
    PlacePhotoFile file,
    String contentType,
  ) async {
    final reserved = await _repository.reserve(
      contentType: contentType,
      sizeBytes: file.size,
    );
    final ticket = reserved.fold<PlaceUploadTicket?>((_) => null, (t) => t);
    if (ticket == null) return reserved.map<PlacePhoto?>((_) => null);

    final put = await _repository.put(ticket, file.bytes);
    final putFailure = put.fold<Failure?>((failure) => failure, (_) => null);
    if (putFailure != null) return Left(putFailure);

    final completed = await _repository.complete(ticket.mediaId);
    return completed.map<PlacePhoto?>((photo) => photo);
  }

  PlacePhotoUploadFailure _refused(
    String source,
    PlacePhotoFile file,
    String code,
  ) => PlacePhotoUploadFailure(
    source: source,
    cause: _failure(source, 422, code),
    file: file,
  );

  AdminApiFailure _failure(String source, int status, String code) =>
      AdminApiFailure(
        source: source,
        statusCode: status,
        errorCode: code,
        details: FailureDetails(statusCode: status),
      );

  /// The given file, or the one chosen in the file dialog.
  FutureEither<PlacePhotoFile?> _pick(UploadPlacePhotoParams params) async {
    final file = params.file;
    if (file != null) return Right(file);
    return _picker.pick();
  }
}
