import 'package:client_feed/src/common/filters/data/api/kezin_feed_count_api.dart';
import 'package:injectable/injectable.dart';

/// The `events_count_feed` operation of the generated `/v1` client.
abstract interface class FeedCountRemoteDataSource {
  Future<int> count({
    String? cityId,
    List<String>? categoryIds,
    String? dateFrom,
    String? dateTo,
    List<String>? languages,
    bool? hasFreeSeats,
  });
}

@Singleton(as: FeedCountRemoteDataSource)
class FeedCountRemoteDataSourceImpl implements FeedCountRemoteDataSource {
  FeedCountRemoteDataSourceImpl(this._api);

  final KezinFeedCountApi _api;

  @override
  Future<int> count({
    String? cityId,
    List<String>? categoryIds,
    String? dateFrom,
    String? dateTo,
    List<String>? languages,
    bool? hasFreeSeats,
  }) async => (await _api.events.eventsCountFeed(
    cityId: cityId,
    categoryIds: categoryIds,
    dateFrom: dateFrom,
    dateTo: dateTo,
    languages: languages,
    hasFreeSeats: hasFreeSeats,
  )).count;
}
