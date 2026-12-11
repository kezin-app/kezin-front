import 'dart:io';

import 'package:client_events/src/features/event_editor/domain/entities/photo_source.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_photo_access_denied_failure.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_photo_picker.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

/// The device camera and gallery picker of the event photos (BRQ-04 R7).
/// The content type comes from the file extension; an unknown one stays
/// null and is refused with its reason. A permission the device refuses is
/// an [EventPhotoAccessDeniedFailure].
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

  static const _deniedCodes = {
    'camera_access_denied',
    'camera_access_denied_without_prompt',
    'camera_access_restricted',
    'photo_access_denied',
  };

  @override
  FutureEither<List<AppPickedFile>> pick(PhotoSource source, int limit) async {
    try {
      final picker = ImagePicker();
      final List<XFile> picked;
      switch (source) {
        case PhotoSource.camera:
          final shot = await picker.pickImage(source: ImageSource.camera);
          picked = [?shot];
        case PhotoSource.gallery:
          // The plugin takes a limit of 2 or more; one free place picks one.
          picked = limit < 2
              ? [?await picker.pickImage(source: ImageSource.gallery)]
              : await picker.pickMultiImage(limit: limit);
      }
      return Right([
        for (final image in picked.take(limit))
          AppPickedFile(
            bytes: await File(image.path).readAsBytes(),
            filename: image.name,
            sourcePath: image.path,
            contentType: _types[image.name.split('.').last.toLowerCase()],
          ),
      ]);
    } on PlatformException catch (error) {
      if (_deniedCodes.contains(error.code)) {
        return Left(
          EventPhotoAccessDeniedFailure(
            photoSource: source,
            source: '$runtimeType.pick',
          ),
        );
      }
      return Left(UnknownFailure(source: '$runtimeType.pick'));
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.pick'));
    }
  }
}
