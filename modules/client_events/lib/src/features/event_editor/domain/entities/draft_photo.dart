import 'package:equatable/equatable.dart';

/// An event photo already uploaded and checked (BRQ-04 R7): the media id the
/// event will carry and the display values. The first photo of a Draft is
/// the cover. The description (alt text) is one for all photos of the Draft:
/// `EventDraft.photosAltText`.
class DraftPhoto extends Equatable {
  const DraftPhoto({
    required this.mediaId,
    required this.url,
    this.filename,
    this.sizeBytes,
  });

  final String mediaId;
  final String url;

  /// The name and size of the picked file, for the photo row of the editor;
  /// null for a photo read from a published event.
  final String? filename;
  final int? sizeBytes;

  @override
  List<Object?> get props => [mediaId, url, filename, sizeBytes];
}
