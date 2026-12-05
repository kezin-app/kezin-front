import 'package:equatable/equatable.dart';

/// A photo or an avatar of an event page: a media URL and its alt text.
class EventImage extends Equatable {
  const EventImage({required this.url, this.altText, this.mediaId});

  final String url;
  final String? altText;

  /// The media id, which identifies a photo in a report (BRQ-11 4.7).
  final String? mediaId;

  @override
  List<Object?> get props => [url, altText, mediaId];
}
