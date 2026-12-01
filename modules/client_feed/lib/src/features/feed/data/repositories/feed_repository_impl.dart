import 'dart:convert';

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

  /// Prefix of the cache key; the key ends with the guest's city id, or
  /// `default` for a user and a guest without a chosen city. It carries no
  /// user id.
  static const cacheKeyPrefix = 'feed_first_page_';

  final FeedRemoteDataSource _remoteDataSource;
  final LocalStorage _storage;

  String _key(String? cityId) => '$cacheKeyPrefix${cityId ?? 'default'}';

  @override
  FutureEither<FeedPage> loadFeed({
    required int page,
    String? cityId,
    List<String> rankingInterestIds = const [],
  }) async {
    try {
      final response = await _remoteDataSource.listFeed(
        page: page,
        limit: pageSize,
        cityId: cityId,
        rankingInterestIds: rankingInterestIds.isEmpty
            ? null
            : rankingInterestIds,
      );
      final result = response.toEntity();
      if (page == 1) await _writeCache(cityId, response);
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
  Future<FeedPage?> readCachedFeed({String? cityId}) async {
    try {
      final raw = await _storage.read(key: _key(cityId));
      if (raw == null) return null;
      final json = jsonDecode(raw);
      if (json is! Map<String, Object?>) return null;
      return EventFeedResponse.fromJson(json).toEntity();
    } on Object {
      // An unreadable cache reads as empty.
      return null;
    }
  }

  Future<void> _writeCache(String? cityId, EventFeedResponse response) async {
    try {
      await _storage.write(
        key: _key(cityId),
        value: jsonEncode(response.toJson()),
      );
    } on Object {
      // The cache is best effort: the feed itself loaded.
    }
  }
}
