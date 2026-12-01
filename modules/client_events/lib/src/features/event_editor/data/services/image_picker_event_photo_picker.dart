import 'dart:io';

import 'package:client_events/src/features/event_editor/domain/repositories/event_photo_picker.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

/// The device gallery picker of the event photos (BRQ-04 R7). The content
/// type comes from the file extension; an unknown one stays null and is
/// refused with its reason.
@Singleton(as: EventPhotoPicker)
class ImagePickerEventPhotoPicker implements EventPhotoPicker {
  const ImagePickerEventPhotoPicker();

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
      final picked = await ImagePicker().pickMultiImage(limit: limit);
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
