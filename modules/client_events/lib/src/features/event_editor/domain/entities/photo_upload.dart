import 'package:client_events/src/features/event_editor/domain/entities/photo_refusal.dart';
import 'package:equatable/equatable.dart';

/// A photo on its way up, or refused (BRQ-04 A17): shown in the photo
/// list until it is a `DraftPhoto` or the Organizer dismisses the reason.
class PhotoUpload extends Equatable {
  const PhotoUpload({
    required this.localId,
    required this.filename,
    this.refusal,
  });

  final String localId;
  final String filename;

  /// Why the photo was refused; null while it uploads.
  final PhotoRefusal? refusal;

  @override
  List<Object?> get props => [localId, filename, refusal];
}
