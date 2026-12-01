import 'package:equatable/equatable.dart';

/// A cover or an avatar of the feed: a media URL and its alt text.
class FeedImage extends Equatable {
  const FeedImage({required this.url, this.altText});

  final String url;
  final String? altText;

  @override
  List<Object?> get props => [url, altText];
}
