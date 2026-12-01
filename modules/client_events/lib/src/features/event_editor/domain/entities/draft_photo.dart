import 'package:equatable/equatable.dart';

/// An event photo already uploaded and checked (BRQ-04 R7): the media id the
/// event will carry, the display values and the description (alt text) the
/// Organizer wrote. The first photo of a Draft is the cover.
class DraftPhoto extends Equatable {
  const DraftPhoto({
    required this.mediaId,
    required this.url,
    this.altText = '',
  });

  final String mediaId;
  final String url;
  final String altText;

  DraftPhoto withAltText(String value) =>
      DraftPhoto(mediaId: mediaId, url: url, altText: value);

  @override
  List<Object?> get props => [mediaId, url, altText];
}
