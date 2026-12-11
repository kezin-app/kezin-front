import 'package:client_events/src/features/event_editor/domain/entities/photo_refusal.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

/// A photo on its way up, or refused (BRQ-04 A17): shown in the photo
/// list until it is a `DraftPhoto` or the Organizer removes it.
class PhotoUpload extends Equatable {
  const PhotoUpload({
    required this.localId,
    required this.file,
    this.refusal,
  });

  final String localId;

  /// The picked file, kept so a failed upload can be tried again.
  final AppPickedFile file;

  /// Why the photo was refused; null while it uploads.
  final PhotoRefusal? refusal;

  String get filename => file.filename;

  @override
  List<Object?> get props => [localId, file.filename, file.sourcePath, refusal];
}
