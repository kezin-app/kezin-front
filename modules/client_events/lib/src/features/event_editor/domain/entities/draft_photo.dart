import 'package:equatable/equatable.dart';

/// An event photo already uploaded and checked (BRQ-04 R7): the media id the
/// event will carry and the display values. The first photo of a Draft is
/// the cover. The description (alt text) is one for all photos of the Draft:
/// `EventDraft.photosAltText`.
class DraftPhoto extends Equatable {
  const DraftPhoto({required this.mediaId, required this.url});

  final String mediaId;
  final String url;

  @override
  List<Object?> get props => [mediaId, url];
}
