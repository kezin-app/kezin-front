import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/location/domain/entities/near_you_selection.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_page.dart';
import 'package:core/core.dart';

/// Reads the feed (`events_list_feed`) and keeps the last first page on the
/// device for the offline state (BRQ-03 A3).
abstract interface class FeedRepository {
  /// Page [page] (1-based) of 20 events. [cityId] and [rankingInterestIds]
  /// are a guest's device choices, [mode] the guest's feed mode (S2); a user
  /// sends none of them. [query] holds the active filters (S3). A successful
  /// first page without filters but the city is cached under [cityId] and
  /// [mode]. [near] is what "near you" is based on (BRQ-03 S6): the district
  /// or the approximate position goes with the request; with one the page
  /// is not cached.
  FutureEither<FeedPage> loadFeed({
    required int page,
    String? cityId,
    FeedMode? mode,
    List<String> rankingInterestIds = const [],
    FeedQuery query = const FeedQuery(),
    NearYouSelection near = const NearYouNothing(),
  });

  /// The cached first page for [cityId] and [mode]; null when none or not
  /// decodable. Fails when the device storage cannot be read.
  FutureEither<FeedPage?> readCachedFeed({String? cityId, FeedMode? mode});

  /// Page [page] (1-based) of 20 events whose title or description matches
  /// [text] (`events_search_events`, BRQ-03 S4). [cityId] and [query] are
  /// the same as for the feed; the results are never cached.
  FutureEither<FeedPage> searchEvents({
    required String text,
    required int page,
    String? cityId,
    FeedQuery query = const FeedQuery(),
  });
}
