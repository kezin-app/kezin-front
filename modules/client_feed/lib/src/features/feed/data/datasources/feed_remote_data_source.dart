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
    List<String>? categoryIds,
    String? dateFrom,
    String? dateTo,
    List<String>? languages,
    bool? hasFreeSeats,
    String? districtId,
    double? nearLat,
    double? nearLng,
  });

  Future<EventFeedResponse> searchEvents({
    required String text,
    required int page,
    required int limit,
    String? cityId,
    List<String>? categoryIds,
    String? dateFrom,
    String? dateTo,
    List<String>? languages,
    bool? hasFreeSeats,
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
    List<String>? categoryIds,
    String? dateFrom,
    String? dateTo,
    List<String>? languages,
    bool? hasFreeSeats,
    String? districtId,
    double? nearLat,
    double? nearLng,
  }) => _api.events.eventsListFeed(
    pageNumber: page,
    limit: limit,
    cityId: cityId,
    mode: mode,
    rankingInterestIds: rankingInterestIds,
    categoryIds: categoryIds,
    dateFrom: dateFrom,
    dateTo: dateTo,
    languages: languages,
    hasFreeSeats: hasFreeSeats,
    districtId: districtId,
    nearLat: nearLat,
    nearLng: nearLng,
  );

  @override
  Future<EventFeedResponse> searchEvents({
    required String text,
    required int page,
    required int limit,
    String? cityId,
    List<String>? categoryIds,
    String? dateFrom,
    String? dateTo,
    List<String>? languages,
    bool? hasFreeSeats,
  }) => _api.events.eventsSearchEvents(
    q: text,
    pageNumber: page,
    limit: limit,
    cityId: cityId,
    categoryIds: categoryIds,
    dateFrom: dateFrom,
    dateTo: dateTo,
    languages: languages,
    hasFreeSeats: hasFreeSeats,
  );
}
