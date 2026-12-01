import 'package:client_feed/src/features/feed/domain/entities/feed_card.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_time_group.dart';

/// A row of the feed list: the header of a time group (before its first
/// card, BRQ-03 S1) or a card.
class FeedRow {
  const FeedRow.header(FeedTimeGroup this.group) : card = null;

  const FeedRow.card(FeedCard this.card) : group = null;

  final FeedTimeGroup? group;
  final FeedCard? card;
}

/// The rows of [cards] in the server's order, with a header whenever the
/// group changes.
List<FeedRow> buildFeedRows(List<FeedCard> cards) {
  final rows = <FeedRow>[];
  FeedTimeGroup? current;
  for (final card in cards) {
    if (card.group != current) {
      current = card.group;
      rows.add(FeedRow.header(card.group));
    }
    rows.add(FeedRow.card(card));
  }
  return rows;
}
