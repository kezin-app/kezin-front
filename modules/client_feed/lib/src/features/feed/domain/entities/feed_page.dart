import 'package:client_feed/src/features/feed/domain/entities/feed_card.dart';
import 'package:equatable/equatable.dart';

/// One page of the feed.
class FeedPage extends Equatable {
  const FeedPage({
    required this.events,
    required this.page,
    required this.hasNext,
    this.fromCache = false,
  });

  final List<FeedCard> events;
  final int page;
  final bool hasNext;

  /// The last first page read from the device while offline (BRQ-03 A3).
  final bool fromCache;

  @override
  List<Object?> get props => [events, page, hasNext, fromCache];
}
