import 'package:client_feed/src/features/feed/domain/entities/feed_page.dart';
import 'package:core/core.dart';

/// Reads the feed (`events_list_feed`) and keeps the last first page on the
/// device for the offline state (BRQ-03 A3).
abstract interface class FeedRepository {
  /// Page [page] (1-based) of 20 events. [cityId] and [rankingInterestIds]
  /// are a guest's device choices; a user sends neither. A successful first
  /// page is cached under [cityId].
  FutureEither<FeedPage> loadFeed({
    required int page,
    String? cityId,
    List<String> rankingInterestIds = const [],
  });

  /// The cached first page for [cityId], or null.
  Future<FeedPage?> readCachedFeed({String? cityId});
}
