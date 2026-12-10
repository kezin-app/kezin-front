import 'dart:convert';

import 'package:client_feed/src/common/feed_mode/domain/entities/feed_cache_key.dart';
import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/location/domain/entities/near_you_selection.dart';
import 'package:client_feed/src/features/feed/data/api/kezin_feed_api.dart';
import 'package:client_feed/src/features/feed/data/datasources/feed_remote_data_source.dart';
import 'package:client_feed/src/features/feed/data/mappers/feed_failure_mapper.dart';
import 'package:client_feed/src/features/feed/data/mappers/feed_mapper.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_page.dart';
import 'package:client_feed/src/features/feed/domain/repositories/feed_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: FeedRepository)
class FeedRepositoryImpl implements FeedRepository {
  FeedRepositoryImpl(this._remoteDataSource, this._storage);

  /// The size of a page in the app (BRQ-03 S1).
  static const pageSize = 20;

  final FeedRemoteDataSource _remoteDataSource;
  final LocalStorage _storage;

  @override
  FutureEither<FeedPage> loadFeed({
    required int page,
    String? cityId,
    FeedMode? mode,
    List<String> rankingInterestIds = const [],
    FeedQuery query = const FeedQuery(),
    NearYouSelection near = const NearYouNothing(),
  }) async {
    try {
      final response = await _remoteDataSource.listFeed(
        page: page,
        limit: pageSize,
        cityId: cityId,
        mode: mode?.wireValue,
        rankingInterestIds: rankingInterestIds.isEmpty
            ? null
            : rankingInterestIds,
        categoryIds: query.categoryIds.isEmpty ? null : query.categoryIds,
        dateFrom: query.dateFrom,
        dateTo: query.dateTo,
        languages: query.languages.isEmpty ? null : query.languages,
        hasFreeSeats: query.hasFreeSeats ? true : null,
        districtId: switch (near) {
          NearYouInDistrict(:final districtId) => districtId,
          _ => null,
        },
        nearLat: switch (near) {
          NearYouPoint(:final location) => location.latitude,
          _ => null,
        },
        nearLng: switch (near) {
          NearYouPoint(:final location) => location.longitude,
          _ => null,
        },
      );
      final result = response.toEntity();
      // Only the page without filters but the city is kept for offline.
      if (page == 1 && query == const FeedQuery() && near is NearYouNothing) {
        await _writeCache(cityId, mode, response);
      }
      return Right(result);
    } on Object catch (error) {
      if (error is Exception) {
        final failure = await error.toFailure(source: '$runtimeType.loadFeed');
        return Left(failure.toFeedFailure());
      }
      // A response that does not match the contract (generated decoders
      // throw errors, not exceptions).
      return Left(InvalidResponseFailure(source: '$runtimeType.loadFeed'));
    }
  }

  @override
  FutureEither<FeedPage> searchEvents({
    required String text,
    required int page,
    String? cityId,
    FeedQuery query = const FeedQuery(),
  }) async {
    try {
      final response = await _remoteDataSource.searchEvents(
        text: text,
        page: page,
        limit: pageSize,
        cityId: cityId,
        categoryIds: query.categoryIds.isEmpty ? null : query.categoryIds,
        dateFrom: query.dateFrom,
        dateTo: query.dateTo,
        languages: query.languages.isEmpty ? null : query.languages,
        hasFreeSeats: query.hasFreeSeats ? true : null,
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      if (error is Exception) {
        final failure = await error.toFailure(
          source: '$runtimeType.searchEvents',
        );
        return Left(failure.toFeedFailure());
      }
      // A response that does not match the contract.
      return Left(InvalidResponseFailure(source: '$runtimeType.searchEvents'));
    }
  }

  @override
  FutureEither<FeedPage?> readCachedFeed({
    String? cityId,
    FeedMode? mode,
  }) async {
    final String? raw;
    try {
      raw = await _storage.read(
        key: feedFirstPageCacheKey(cityId: cityId, mode: mode),
      );
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.readCachedFeed'));
    }
    if (raw == null) return const Right(null);
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, Object?>) return const Right(null);
      return Right(EventFeedResponse.fromJson(json).toEntity());
    } on Object {
      // A cache that cannot be decoded reads as empty.
      return const Right(null);
    }
  }

  Future<void> _writeCache(
    String? cityId,
    FeedMode? mode,
    EventFeedResponse response,
  ) async {
    try {
      await _storage.write(
        key: feedFirstPageCacheKey(cityId: cityId, mode: mode),
        value: jsonEncode(response.toJson()),
      );
    } on Object {
      // The cache is best effort: the feed itself loaded.
    }
  }
}
