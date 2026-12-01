import 'package:equatable/equatable.dart';

/// A photo or an avatar of an event page: a media URL and its alt text.
class EventImage extends Equatable {
  const EventImage({required this.url, this.altText});

  final String url;
  final String? altText;

  @override
  List<Object?> get props => [url, altText];
}
