import 'package:admin_places/src/features/place_form/domain/entities/place_draft.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_photo_file.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/place_photo_upload_failure.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/upload_place_photo_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'place_photo_upload_event.dart';
part 'place_photo_upload_state.dart';

/// Uploads a photo of a place, one at a time (BRQ-13 S6 step 1; D-24): from the
/// file dialog or from a dropped file, with a retry of the same file.
@injectable
class PlacePhotoUploadBloc
    extends Bloc<PlacePhotoUploadEvent, PlacePhotoUploadState> {
  PlacePhotoUploadBloc(this._uploadPlacePhotoUseCase)
    : super(const PlacePhotoUploadState()) {
    on<PlacePhotoChooseRequestedEvent>(
      (event, emit) => _upload(emit, event.photoCount, null),
    );
    on<PlacePhotoFileDroppedEvent>(
      (event, emit) => _upload(emit, event.photoCount, event.file),
    );
    on<PlacePhotoRetriedEvent>(
      (event, emit) => _upload(emit, event.photoCount, state.file),
    );
    on<PlacePhotoDismissedEvent>(
      (event, emit) => emit(const PlacePhotoUploadState()),
    );
  }

  final UploadPlacePhotoUseCase _uploadPlacePhotoUseCase;

  Future<void> _upload(
    Emitter<PlacePhotoUploadState> emit,
    int photoCount,
    PlacePhotoFile? file,
  ) async {
    // One upload at a time: a second one while one runs is ignored.
    if (state.status.isLoading) return;
    emit(
      PlacePhotoUploadState(
        status: const StateStatus.loading(),
        filename: file?.filename,
        file: file,
      ),
    );
    final result = await _uploadPlacePhotoUseCase(
      UploadPlacePhotoParams(photoCount: photoCount, file: file),
    );
    if (emit.isDone) return;
    result.fold(
      (failure) {
        // A failure after the file was known carries it, for the retry.
        final failed = failure is PlacePhotoUploadFailure ? failure.file : file;
        emit(
          PlacePhotoUploadState(
            status: StateStatus.error(
              failure is PlacePhotoUploadFailure ? failure.cause : failure,
            ),
            filename: failed?.filename,
            file: failed,
          ),
        );
      },
      // A closed file dialog leaves nothing to show.
      (photo) => emit(
        photo == null
            ? const PlacePhotoUploadState()
            : PlacePhotoUploadState(
                status: const StateStatus.success(),
                uploaded: photo,
              ),
      ),
    );
  }
}
