import 'package:admin_places/src/features/place_form/domain/entities/place_photo_file.dart';
import 'package:admin_places/src/features/place_form/domain/services/place_photo_picker.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Opens the browser's file dialog through the shared `AppFilePicker`.
@LazySingleton(as: PlacePhotoPicker)
class AppFilePlacePhotoPicker implements PlacePhotoPicker {
  const AppFilePlacePhotoPicker();

  @override
  FutureEither<PlacePhotoFile?> pick() async {
    try {
      final file = await AppFilePicker.pickFile();
      if (file == null) return const Right(null);
      return Right(
        PlacePhotoFile(
          bytes: file.bytes,
          filename: file.filename,
          contentType: file.contentType,
        ),
      );
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.pick'));
    }
  }
}
