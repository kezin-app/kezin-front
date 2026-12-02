import 'dart:io';

import 'package:client_safety/src/features/reports/domain/repositories/evidence_picker.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

/// The device gallery picker of the screenshots of a report. The content
/// type comes from the file extension; an unknown one stays null and the
/// upload refuses it.
@Singleton(as: EvidencePicker)
class ImagePickerEvidencePicker implements EvidencePicker {
  const ImagePickerEvidencePicker();

  static const _types = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'heic': 'image/heic',
    'heif': 'image/heic',
  };

  @override
  FutureEither<List<AppPickedFile>> pick(int limit) async {
    try {
      final picker = ImagePicker();
      // `pickMultiImage` needs a limit of at least two.
      final picked = limit < 2
          ? [?await picker.pickImage(source: ImageSource.gallery)]
          : await picker.pickMultiImage(limit: limit);
      return Right([
        for (final image in picked.take(limit))
          AppPickedFile(
            bytes: await File(image.path).readAsBytes(),
            filename: image.name,
            sourcePath: image.path,
            contentType: _types[image.name.split('.').last.toLowerCase()],
          ),
      ]);
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.pick'));
    }
  }
}
