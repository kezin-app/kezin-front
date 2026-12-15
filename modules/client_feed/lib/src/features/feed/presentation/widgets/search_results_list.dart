import 'dart:async';

import 'package:client_feed/src/features/feed/domain/entities/feed_card.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_card_tile.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_footer.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// The cards that match the query, in the order of the server (relevance,
/// BRQ-03 S4); the next page loads at the end, "That's all for now" closes
/// the list.
class SearchResultsList extends StatelessWidget {
  const SearchResultsList({
    required this.events,
    required this.hasNext,
    required this.isLoadingMore,
    required this.loadMoreFailed,
    required this.onLoadMore,
    required this.onOpenEvent,
    required this.onOpenOrganizer,
    super.key,
  });

  final List<FeedCard> events;
  final bool hasNext;
  final bool isLoadingMore;
  final bool loadMoreFailed;
  final VoidCallback onLoadMore;
  final FutureOr<void> Function(String eventId) onOpenEvent;
  final ValueChanged<String> onOpenOrganizer;

  @override
  Widget build(BuildContext context) => ListView.separated(
    padding: const EdgeInsets.all(KezinSpacing.spacing16),
    itemCount: events.length + 1,
    separatorBuilder: (context, index) =>
        const SizedBox(height: KezinSpacing.spacing12),
    itemBuilder: (context, index) {
      if (index == events.length) {
        return FeedFooter(
          hasNext: hasNext,
          isLoadingMore: isLoadingMore,
          loadMoreFailed: loadMoreFailed,
          onLoadMore: onLoadMore,
        );
      }
      return FeedCardTile(
        card: events[index],
        onOpenEvent: onOpenEvent,
        onOpenOrganizer: onOpenOrganizer,
      );
    },
  );
}
