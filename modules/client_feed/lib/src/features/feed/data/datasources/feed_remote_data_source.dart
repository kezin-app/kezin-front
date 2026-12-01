import 'package:client_feed/src/features/feed/data/api/kezin_feed_api.dart';
import 'package:injectable/injectable.dart';

/// The `events_list_feed` operation of the generated `/v1` client.
abstract interface class FeedRemoteDataSource {
  Future<EventFeedResponse> listFeed({
    required int page,
    required int limit,
    String? cityId,
    String? mode,
    List<String>? rankingInterestIds,
  });
}

@Singleton(as: FeedRemoteDataSource)
class FeedRemoteDataSourceImpl implements FeedRemoteDataSource {
  FeedRemoteDataSourceImpl(this._api);

  final KezinFeedApi _api;

  @override
  Future<EventFeedResponse> listFeed({
    required int page,
    required int limit,
    String? cityId,
    String? mode,
    List<String>? rankingInterestIds,
  }) => _api.events.eventsListFeed(
    pageNumber: page,
    limit: limit,
    cityId: cityId,
    mode: mode,
    rankingInterestIds: rankingInterestIds,
  );
}
