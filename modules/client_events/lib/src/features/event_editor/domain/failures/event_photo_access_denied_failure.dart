import 'package:client_events/src/features/event_editor/domain/entities/photo_source.dart';
import 'package:core/core.dart';

/// The device refused the camera or the photo library; only the device
/// settings can allow it again.
final class EventPhotoAccessDeniedFailure extends Failure {
  const EventPhotoAccessDeniedFailure({
    required this.photoSource,
    required super.source,
  });

  final PhotoSource photoSource;
}
